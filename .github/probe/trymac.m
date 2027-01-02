#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <Metal/Metal.h>
#import <VideoToolbox/VideoToolbox.h>
#import <Accelerate/Accelerate.h>
#import <IOKit/IOKitLib.h>
#include <mach-o/getsect.h>
#include <mach-o/ldsyms.h>
#include <sys/resource.h>
#include <sys/sysctl.h>
#include <dlfcn.h>
#include <mach/mach.h>
extern int sandbox_init(const char *rules, uint64_t flags, char **why);
static double now(void) { return CACurrentMediaTime() * 1000; }
static double used(void) { struct rusage r; getrusage(RUSAGE_SELF, &r); return (r.ru_utime.tv_sec + r.ru_stime.tv_sec) * 1e3 + (r.ru_utime.tv_usec + r.ru_stime.tv_usec) / 1e3; }
static NSString *system_says(const char *name) { char b[256] = ""; size_t n = sizeof b; sysctlbyname(name, b, &n, NULL, 0); return @(b); }

typedef struct { uint32_t code, w, h, count; NSData *setup; NSMutableArray<NSData *> *data; double *times; } Film;
static BOOL load(const char *name, Film *f) {
  char section[20]; snprintf(section, sizeof section, "__%s", name); unsigned long size = 0; const uint8_t *p = getsectiondata(&_mh_execute_header, "__FILMS", section, &size); if (!p) return NO; uint32_t n;
  memcpy(&n, p, 4); f->code = CFSwapInt32BigToHost(n); if (f->code == 'hev1') f->code = 'hvc1'; memcpy(&f->w, p + 4, 4); memcpy(&f->h, p + 8, 4); memcpy(&n, p + 12, 4); f->setup = [NSData dataWithBytes:p + 16 length:n]; p += 16 + n; memcpy(&f->count, p, 4); p += 4; f->data = [NSMutableArray new]; f->times = calloc(f->count, 8);
  for (uint32_t i = 0; i < f->count; i++) { memcpy(&f->times[i], p + 4, 8); memcpy(&n, p + 12, 4); [f->data addObject:[NSData dataWithBytes:p + 16 length:n]]; p += 16 + n; } return YES;
}
typedef struct { int made, failed; OSStatus last; CVPixelBufferRef kept; } Out;
static void got(void *me, void *frame, OSStatus e, VTDecodeInfoFlags flags, CVImageBufferRef b, CMTime at, CMTime lasts) { Out *o = me; if (e || !b) { o->failed++; o->last = e; return; } o->made++; if (o->kept) CVPixelBufferRelease(o->kept); o->kept = CVPixelBufferRetain(b); }
static VTDecompressionSessionRef begin(Film f, CMFormatDescriptionRef *d, Out *o, int chip, OSStatus *e) {
  NSString *box = f.code == 'avc1' ? @"avcC" : f.code == 'hvc1' ? @"hvcC" : f.code == 'vp09' ? @"vpcC" : @"av1C"; *e = CMVideoFormatDescriptionCreate(NULL, f.code, f.w, f.h, (__bridge CFDictionaryRef)@{ (id)kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms: @{ box: f.setup } }, d); if (*e) return NULL;
  NSDictionary *how = chip == 1 ? @{ (id)kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder: @YES } : chip == 0 ? @{ (id)kVTVideoDecoderSpecification_EnableHardwareAcceleratedVideoDecoder: @NO } : @{}, *want = @{ (id)kCVPixelBufferPixelFormatTypeKey: @(kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange), (id)kCVPixelBufferIOSurfacePropertiesKey: @{} };
  VTDecompressionOutputCallbackRecord to = { got, o }; VTDecompressionSessionRef s = NULL; *e = VTDecompressionSessionCreate(NULL, *d, (__bridge CFDictionaryRef)how, (__bridge CFDictionaryRef)want, &to, &s); return s;
}
static OSStatus put(VTDecompressionSessionRef s, CMFormatDescriptionRef d, NSData *x, double at) {
  CMBlockBufferRef b = NULL; CMSampleBufferRef m = NULL; size_t n = x.length; CMBlockBufferCreateWithMemoryBlock(NULL, NULL, n, NULL, NULL, 0, n, kCMBlockBufferAssureMemoryNowFlag, &b); CMBlockBufferReplaceDataBytes(x.bytes, b, 0, n);
  CMSampleTimingInfo t = { kCMTimeInvalid, CMTimeMakeWithSeconds(at, 90000), kCMTimeInvalid }; OSStatus e = CMSampleBufferCreateReady(NULL, b, d, 1, 1, &t, 1, &n, &m); if (e) { CFRelease(b); return e; } e = VTDecompressionSessionDecodeFrame(s, m, 0, NULL, NULL); CFRelease(m); CFRelease(b); return e;
}
static int chip(const char *name, const char *rules, int cold) {
  Film f; if (!load(name, &f)) { printf("  %s: not in here\n", name); return 1; } BOOL has = YES; if (cold != 1) { VTRegisterSupplementalVideoDecoderIfAvailable(f.code); has = VTIsHardwareDecodeSupported(f.code); }
  if (cold == 2) { Out x = {0}; CMFormatDescriptionRef y = NULL; OSStatus e; VTDecompressionSessionRef s = begin(f, &y, &x, has ? 1 : 2, &e); if (s) { put(s, y, f.data[0], 0); VTDecompressionSessionInvalidate(s); CFRelease(s); } if (x.kept) CVPixelBufferRelease(x.kept); }
  if (rules) { NSString *r = [NSString stringWithContentsOfFile:@(rules) encoding:NSUTF8StringEncoding error:nil]; char *why = NULL; if (sandbox_init(r.UTF8String, 0, &why)) { printf("  the rules make no sense: %s\n", why ?: ""); return 3; } }
  if (cold == 1) { VTRegisterSupplementalVideoDecoderIfAvailable(f.code); has = VTIsHardwareDecodeSupported(f.code); }
  Out o = {0}; CMFormatDescriptionRef d = NULL; OSStatus e; double t = now(); VTDecompressionSessionRef s = begin(f, &d, &o, has ? 1 : 2, &e); double opened = now() - t; const char *who = "by the chip"; if (!s && has && !rules) { printf("  %-9s macOS says there is a chip, but gives no session (%d)\n", name, (int)e); d = NULL; s = begin(f, &d, &o, 2, &e); who = "by Apple's own code"; } if (!has) who = "by Apple's own code"; if (!s) { printf("  %-9s chip: %s, no session (%d)\n", name, has ? "yes" : "no", (int)e); return 5; }
  uint32_t most = rules ? MIN(f.count, 6) : f.count; double c = used(), longest = 0, first = 0; t = now(); for (uint32_t i = 0; i < most; i++) { double a = now(); put(s, d, f.data[i], f.times[i]); a = now() - a; if (i == 0) first = a; else longest = MAX(longest, a); } double all = now() - t, own = used() - c;
  printf("  %-9s %s, %ux%u: %d of %u made, %d failed (%d); begins in %.0f ms, first picture %.0f ms, then %.2f ms each (longest %.1f), %.2f ms of this process\n", name, who, f.w, f.h, o.made, most, o.failed, (int)o.last, opened, first, (all - first) / MAX(1, most - 1), longest, own / most); VTDecompressionSessionInvalidate(s); return o.made + 2 >= (int)most && !o.failed ? 0 : 6;
}

static const int yuv[8][3] = { {16,128,128}, {235,128,128}, {126,128,128}, {63,102,240}, {173,42,26}, {32,240,118}, {180,90,140}, {80,140,150} };
static IOSurface *planes(uint32_t kind, NSString *mark) {
  size_t w = 1280, h = 720, y = w * h; NSDictionary *(^plane)(size_t, size_t, size_t, int) = ^(size_t a, size_t wide, size_t high, int bytes) { return @{ @"IOSurfacePlaneWidth": @(wide), @"IOSurfacePlaneHeight": @(high), @"IOSurfacePlaneBytesPerRow": @(w), @"IOSurfacePlaneOffset": @(a), @"IOSurfacePlaneSize": @(w * high), @"IOSurfacePlaneBytesPerElement": @(bytes) }; };
  IOSurface *s = [[IOSurface alloc] initWithProperties:@{ @"IOSurfaceWidth": @(w), @"IOSurfaceHeight": @(h), @"IOSurfacePixelFormat": @(kind), @"IOSurfaceAllocSize": @(y * 3 / 2), @"IOSurfacePlaneInfo": @[plane(0, w, h, 1), plane(y, w / 2, h / 2, 2)] }]; if (mark) [s setAttachment:mark forKey:@"IOSurfaceYCbCrMatrix"];
  [s lockWithOptions:0 seed:NULL]; uint8_t *a = [s baseAddressOfPlaneAtIndex:0], *c = [s baseAddressOfPlaneAtIndex:1]; size_t ra = [s bytesPerRowOfPlaneAtIndex:0], rc = [s bytesPerRowOfPlaneAtIndex:1];
  for (size_t j = 0; j < h; j++) for (size_t i = 0; i < w; i++) a[j * ra + i] = yuv[i * 8 / w][0]; for (size_t j = 0; j < h / 2; j++) for (size_t i = 0; i < w / 2; i++) { c[j * rc + 2 * i] = yuv[i * 16 / w][1]; c[j * rc + 2 * i + 1] = yuv[i * 16 / w][2]; } [s unlockWithOptions:0 seed:NULL]; return s;
}
static int colours(void) {
  id<MTLDevice> gpu = MTLCreateSystemDefaultDevice(); if (!gpu) { printf("  no graphics card\n"); return 1; } printf("  %s\n", gpu.name.UTF8String); IOSurface *cv = planes('420v', nil); CVPixelBufferRef b = NULL; CVPixelBufferCreateWithIOSurface(NULL, (__bridge IOSurfaceRef)cv, NULL, &b); if (b) { CVBufferSetAttachment(b, kCVImageBufferYCbCrMatrixKey, kCVImageBufferYCbCrMatrix_ITU_R_709_2, kCVAttachmentMode_ShouldPropagate); }
  NSArray *all = @[ @[@"no mark", planes('420v', nil)], @[@"marked as HD", planes('420v', @"ITU_R_709_2")], @[@"by CoreVideo", cv], @[@"marked as SD", planes('420v', @"ITU_R_601_4")], @[@"all numbers, HD", planes('420f', @"ITU_R_709_2")] ]; int n = (int)all.count;
  CALayer *root = [CALayer layer]; root.frame = CGRectMake(0, 0, 320, n * 20); for (int i = 0; i < n; i++) { CALayer *l = [CALayer layer]; l.frame = CGRectMake(0, i * 20, 320, 20); l.contents = all[i][1]; [root addSublayer:l]; }
  MTLTextureDescriptor *td = [MTLTextureDescriptor texture2DDescriptorWithPixelFormat:MTLPixelFormatBGRA8Unorm width:320 height:n * 20 mipmapped:NO]; td.usage = MTLTextureUsageRenderTarget | MTLTextureUsageShaderRead; td.storageMode = MTLStorageModeShared; id<MTLTexture> tx = [gpu newTextureWithDescriptor:td]; id<MTLCommandQueue> q = [gpu newCommandQueue]; CARenderer *r = [CARenderer rendererWithMTLTexture:tx options:@{ kCARendererMetalCommandQueue: q }]; r.layer = root; r.bounds = root.frame; [CATransaction flush];
  for (int i = 0; i < 3; i++) { [r beginFrameAtTime:CACurrentMediaTime() timeStamp:NULL]; [r addUpdateRect:r.bounds]; [r render]; [r endFrame]; id<MTLCommandBuffer> cb = [q commandBuffer]; [cb commit]; [cb waitUntilCompleted]; usleep(60000); }
  uint8_t *px = calloc(n * 20 * 320, 4); [tx getBytes:px bytesPerRow:1280 fromRegion:MTLRegionMake2D(0, 0, 320, n * 20) mipmapLevel:0]; printf("  %-16s black, white, grey, (255 1 0), (0 255 1), (1 0 255), (212 193 111), (114 60 100)\n", "HD should be");
  for (int i = 0; i < n; i++) { uint8_t *line = px + (i * 20 + 10) * 1280; printf("  %-16s", [all[i][0] UTF8String]); for (int k = 0; k < 8; k++) { uint8_t *c = line + (k * 40 + 20) * 4; printf(" (%d %d %d)", c[2], c[1], c[0]); } printf("\n"); }
  return 0;
}

static NSDictionary *battery(void) { io_service_t s = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery")); if (!s) return nil; CFMutableDictionaryRef d = NULL; IORegistryEntryCreateCFProperties(s, &d, NULL, 0); IOObjectRelease(s); return CFBridgingRelease(d); }
static double load_now(void) { NSDictionary *b = battery(); NSNumber *x = b[@"PowerTelemetryData"][@"SystemLoad"]; return x ? x.doubleValue : -1; }
static double drain_now(void) { NSDictionary *b = battery(); if (!b) return -1; return -[b[@"InstantAmperage"] longLongValue] * [b[@"Voltage"] doubleValue] / 1000; }
typedef CFMutableDictionaryRef (*CopyGroup)(CFStringRef, CFStringRef, uint64_t, uint64_t, uint64_t); typedef void *(*Subscribe)(void *, CFMutableDictionaryRef, CFMutableDictionaryRef *, uint64_t, CFTypeRef); typedef CFDictionaryRef (*Samples)(void *, CFMutableDictionaryRef, CFTypeRef); typedef CFDictionaryRef (*Delta)(CFDictionaryRef, CFDictionaryRef, CFTypeRef); typedef int64_t (*Value)(CFDictionaryRef, int); typedef CFStringRef (*Name)(CFDictionaryRef);
static void *report; static CFMutableDictionaryRef channels, chosen; static void *subscription;
static CFDictionaryRef energies(void) {
  if (!report) { report = dlopen("/usr/lib/libIOReport.dylib", RTLD_NOW); if (!report) return NULL; CopyGroup g = dlsym(report, "IOReportCopyChannelsInGroup"); Subscribe s = dlsym(report, "IOReportCreateSubscription"); if (!g || !s) return NULL; CFMutableDictionaryRef c = g(CFSTR("Energy Model"), NULL, 0, 0, 0); if (!c) return NULL; channels = CFDictionaryCreateMutableCopy(NULL, 0, c); subscription = s(NULL, channels, &chosen, 0, NULL); }
  Samples x = report ? dlsym(report, "IOReportCreateSamples") : NULL; return x && subscription && chosen ? x(subscription, chosen, NULL) : NULL;
}
static void tell_energies(CFDictionaryRef a, CFDictionaryRef b, double seconds) {
  if (!a || !b) { printf("    the parts of the chip: macOS doesn't say\n"); return; } CFDictionaryRef d = ((Delta)dlsym(report, "IOReportCreateSamplesDelta"))(a, b, NULL); NSArray *all = ((__bridge NSDictionary *)d)[@"IOReportChannels"]; Value v = dlsym(report, "IOReportSimpleGetIntegerValue"); Name n = dlsym(report, "IOReportChannelGetChannelName"), u = dlsym(report, "IOReportChannelGetUnitLabel"); NSMutableArray *out = [NSMutableArray new];
  for (NSDictionary *c in all) { NSString *name = (__bridge NSString *)n((__bridge CFDictionaryRef)c), *unit = [(__bridge NSString *)u((__bridge CFDictionaryRef)c) stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceCharacterSet]; double x = v((__bridge CFDictionaryRef)c, 0); double mw = x / ([unit isEqual:@"nJ"] ? 1e6 : [unit isEqual:@"uJ"] ? 1e3 : 1) / seconds; if (mw >= 5) [out addObject:@[@(mw), name ?: @"?"]]; }
  [out sortUsingComparator:^(NSArray *p, NSArray *q) { return [q[0] compare:p[0]]; }]; printf("    the parts of the chip, mW:"); for (NSArray *x in [out subarrayWithRange:NSMakeRange(0, MIN(out.count, 18))]) printf(" %s %.0f,", [x[1] UTF8String], [x[0] doubleValue]); printf("\n");
}
static double machine(void) { host_cpu_load_info_data_t l; mach_msg_type_number_t n = HOST_CPU_LOAD_INFO_COUNT; host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, (host_info_t)&l, &n); return (l.cpu_ticks[0] + l.cpu_ticks[1] + l.cpu_ticks[3]) * 10.0; }
static CGRect fitted(double w, double h, CGRect r) { double k = MIN(r.size.width / w, r.size.height / h); return CGRectMake((r.size.width - w * k) / 2, (r.size.height - h * k) / 2, w * k, h * k); }
static int power(int way, double seconds) {
  const char *names[] = { "nothing, a black screen", "the chip, and planes for the window server", "no chip, and planes for the window server", "no chip, and pixels in the size of the screen, as we do it now" }; Film f; if (!load("h264", &f)) return 1;
  NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular]; [app finishLaunching]; NSScreen *screen = NSScreen.mainScreen; NSWindow *w = [[NSWindow alloc] initWithContentRect:screen.frame styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO]; w.level = NSScreenSaverWindowLevel; w.backgroundColor = NSColor.blackColor; NSView *view = w.contentView; view.wantsLayer = YES; CALayer *l = [CALayer layer]; l.frame = fitted(f.w, f.h, view.bounds); l.contentsGravity = kCAGravityResize; [view.layer addSublayer:l]; [w makeKeyAndOrderFront:nil]; [app activateIgnoringOtherApps:YES]; [NSCursor hide];
  Out o = {0}; CMFormatDescriptionRef d = NULL; OSStatus e = 0; VTDecompressionSessionRef s = way ? begin(f, &d, &o, way == 1 ? 1 : 0, &e) : NULL; if (way && !s) { printf("  %s: no session (%d)\n", names[way], (int)e); return 5; }
  CGFloat k = screen.backingScaleFactor; size_t W = l.frame.size.width * k, H = l.frame.size.height * k; NSMutableArray *leaves = [NSMutableArray new]; vImage_YpCbCrToARGB info; vImage_YpCbCrPixelRange range = { 16, 128, 235, 240, 235, 16, 240, 16 }; vImageConvert_YpCbCrToARGB_GenerateConversion(kvImage_YpCbCrToARGBMatrix_ITU_R_709_2, &range, &info, kvImage420Yp8_CbCr8, kvImageARGB8888, 0); uint8_t *rgb = way == 3 ? malloc(f.w * f.h * 4) : NULL;
  if (way == 3) for (int i = 0; i < 3; i++) { IOSurface *x = [[IOSurface alloc] initWithProperties:@{ IOSurfacePropertyKeyWidth: @(W), IOSurfacePropertyKeyHeight: @(H), IOSurfacePropertyKeyBytesPerElement: @4, IOSurfacePropertyKeyPixelFormat: @(0x42475241) }]; [x setAttachment:@"kCGColorSpaceSRGB" forKey:@"IOSurfaceColorSpace"]; [leaves addObject:x]; }
  double start = now(), half = start + seconds * 400, m0 = machine(), at0 = now(), sum = 0, drain = 0; int n = 0, count = 0, seen = 0; CFDictionaryRef a = NULL; NSMutableString *series = [NSMutableString new]; double next_look = start + 1000; BOOL counts = NO;
  while (now() - start < seconds * 1000) { @autoreleasepool {
    NSEvent *x; while ((x = [app nextEventMatchingMask:NSEventMaskAny untilDate:nil inMode:NSDefaultRunLoopMode dequeue:YES])) [app sendEvent:x];
    if (!counts && now() > half) { counts = YES; a = energies(); m0 = machine(); at0 = now(); seen = o.made; }
    if (now() > next_look) { next_look += 1000; double y = load_now(), z = drain_now(); [series appendFormat:@" %.0f", y]; if (counts) { sum += y; drain += z; n++; } }
    if (way) { put(s, d, f.data[count % f.count], count / 60.0); CVPixelBufferRef b = o.kept; if (b) { id what = (__bridge id)CVPixelBufferGetIOSurface(b);
        if (way == 3) { IOSurface *to = leaves[count % 3]; CVPixelBufferLockBaseAddress(b, kCVPixelBufferLock_ReadOnly); vImage_Buffer y = { CVPixelBufferGetBaseAddressOfPlane(b, 0), f.h, f.w, CVPixelBufferGetBytesPerRowOfPlane(b, 0) }, c = { CVPixelBufferGetBaseAddressOfPlane(b, 1), f.h / 2, f.w / 2, CVPixelBufferGetBytesPerRowOfPlane(b, 1) }, mid = { rgb, f.h, f.w, f.w * 4 }; const uint8_t map[4] = { 3, 2, 1, 0 }; vImageConvert_420Yp8_CbCr8ToARGB8888(&y, &c, &mid, &info, map, 255, 0); CVPixelBufferUnlockBaseAddress(b, kCVPixelBufferLock_ReadOnly); [to lockWithOptions:0 seed:NULL]; vImage_Buffer end = { to.baseAddress, H, W, to.bytesPerRow }; vImageScale_ARGB8888(&mid, &end, NULL, 0); [to unlockWithOptions:0 seed:NULL]; what = to; }
        [CATransaction begin]; [CATransaction setDisableActions:YES]; l.contents = what; [CATransaction commit]; } }
    count++; double due = start + count * 1000 / 60.0 - now(); if (due > 0) usleep(due * 1000); } }
  double took = (now() - at0) / 1000; CFDictionaryRef b = energies(); printf("  %s: ", names[way]); if (n && sum > 0) printf("%.0f mW the whole computer", sum / n); else printf("macOS names no load"); if (n && battery()) printf(", %.0f mW out of the battery", drain / n); printf("; %.1f pictures a second; all processors together %.0f ms a second\n    each second:%s\n", (o.made - seen) / took, (machine() - m0) / took, series.UTF8String); tell_energies(a, b, took); return 0;
}

static NSString *run(NSArray *words, double limit, int *code) {
  NSTask *t = [NSTask new]; NSPipe *p = [NSPipe pipe]; t.executableURL = [words[0] isEqual:@"self"] ? NSBundle.mainBundle.executableURL : [NSURL fileURLWithPath:words[0]]; t.arguments = [words subarrayWithRange:NSMakeRange(1, words.count - 1)]; t.standardOutput = p; t.standardError = p; if (![t launchAndReturnError:nil]) return @"  it did not start\n"; pid_t pid = t.processIdentifier;
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, limit * NSEC_PER_SEC), dispatch_get_global_queue(0, 0), ^{ if (t.running && t.processIdentifier == pid) kill(pid, SIGKILL); }); NSData *d = [p.fileHandleForReading readDataToEndOfFile]; [t waitUntilExit]; if (code) *code = t.terminationReason == NSTaskTerminationReasonExit ? t.terminationStatus : 1000 + t.terminationStatus; return [[NSString alloc] initWithData:d encoding:NSUTF8StringEncoding] ?: @"";
}
static NSString *rule(NSString *op, NSString *what) {
  what = [what stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet]; if ([op isEqual:@"mach-lookup"]) return [NSString stringWithFormat:@"(allow mach-lookup (global-name \"%@\"))", what]; if ([op hasPrefix:@"file-"]) return [NSString stringWithFormat:@"(allow %@ (literal \"%@\"))", op, what]; if ([op hasPrefix:@"sysctl"]) return [NSString stringWithFormat:@"(allow %@ (sysctl-name \"%@\"))", op, what];
  if ([op hasPrefix:@"iokit-open"]) return [NSString stringWithFormat:@"(allow %@ (iokit-user-client-class \"%@\"))", op, what]; if ([op hasPrefix:@"iokit-get"]) return [NSString stringWithFormat:@"(allow %@)", op]; if ([op hasPrefix:@"ipc-posix"]) return [NSString stringWithFormat:@"(allow %@ (ipc-posix-name \"%@\"))", op, what]; if ([op hasPrefix:@"user-preference"]) return [NSString stringWithFormat:@"(allow %@ (preference-domain \"%@\"))", op, what]; return [NSString stringWithFormat:@"(allow %@)", op];
}
static BOOL tries(NSString *how, NSArray *rules, NSString *film, NSMutableArray *more, NSString **said) {
  NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"trymac.sb"]; [[@"(version 1)(deny default)" stringByAppendingString:[rules componentsJoinedByString:@""]] writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:nil]; NSDateFormatter *f = [NSDateFormatter new]; f.dateFormat = @"yyyy-MM-dd HH:mm:ss"; NSString *from = [f stringFromDate:NSDate.date]; int code = 0; *said = run(@[@"self", how, film, path], 20, &code); if (code == 0) return YES; if (!more) return NO;
  usleep(1500000); NSString *log = run(@[@"/usr/bin/log", @"show", @"--style", @"compact", @"--start", from, @"--predicate", @"eventMessage CONTAINS \"deny\""], 60, NULL); NSRegularExpression *e = [NSRegularExpression regularExpressionWithPattern:@"Sandbox: trymac\\(\\d+\\) deny\\(\\d+\\) (\\S+)(?: ([^\\n]*))?" options:0 error:nil];
  for (NSTextCheckingResult *m in [e matchesInString:log options:0 range:NSMakeRange(0, log.length)]) { NSRange r = [m rangeAtIndex:2]; NSString *x = rule([log substringWithRange:[m rangeAtIndex:1]], r.location == NSNotFound ? @"" : [log substringWithRange:r]); if (![rules containsObject:x] && ![more containsObject:x]) [more addObject:x]; }
  if (!more.count && [log rangeOfString:@"log:"].location == 0) *said = [*said stringByAppendingFormat:@"  the log: %@", [log substringToIndex:MIN(log.length, 200)]]; return NO;
}
static void rights(NSString *how, NSString *film) {
  NSMutableArray *rules = [NSMutableArray new]; BOOL ok = NO; NSString *said = @""; int rounds = 0; for (; rounds < 16 && !ok; rounds++) { NSMutableArray *more = [NSMutableArray new]; ok = tries(how, rules, film, more, &said); if (!ok && !more.count) break; [rules addObjectsFromArray:more]; }
  if (!ok) { printf("  %s, %s: doesn't work locked in, after %d rounds with %lu rights: %s\n", film.UTF8String, how.UTF8String, rounds, rules.count, [[said stringByReplacingOccurrencesOfString:@"\n" withString:@" / "] UTF8String]); for (NSString *x in rules) printf("      %s\n", x.UTF8String); return; }
  for (NSString *x in [rules copy]) { NSMutableArray *rest = [rules mutableCopy]; [rest removeObject:x]; if (tries(how, rest, film, nil, &said)) rules = rest; } printf("  %s, %s: needs %lu rights\n", film.UTF8String, [how isEqual:@"cold"] ? "locked in before it asks for anything" : [how isEqual:@"warm"] ? "after a first film of its own" : "asks for the chip first", rules.count); for (NSString *x in rules) printf("      %s\n", x.UTF8String);
}
int main(int n, char **v) { @autoreleasepool {
  setvbuf(stdout, NULL, _IONBF, 0); NSString *mode = n > 1 ? @(v[1]) : @"";
  if ([mode isEqual:@"chip"]) return chip(v[2], NULL, 0); if ([mode isEqual:@"lock"]) return chip(v[2], v[3], 0); if ([mode isEqual:@"cold"]) return chip(v[2], v[3], 1); if ([mode isEqual:@"warm"]) return chip(v[2], v[3], 2); if ([mode isEqual:@"colours"]) return colours(); if ([mode isEqual:@"power"]) return power(atoi(v[2]), atof(v[3]));
  NSArray *films = @[@"h264", @"h264_4k", @"hevc", @"vp9", @"av1"]; double seconds = n > 1 ? atof(v[1]) : 22; NSProcessInfo *p = NSProcessInfo.processInfo;
  printf("Hemoglobin: what only a real Mac can tell about films. It takes about three minutes, and for the last one and a half a film covers the screen:\nplease leave the Mac alone then, best without its cable. Nothing leaves this computer. Then send all of this text.\n\n%s, %s, macOS %s, %lu processors, %llu GB\n", system_says("hw.model").UTF8String, system_says("machdep.cpu.brand_string").UTF8String, p.operatingSystemVersionString.UTF8String, p.activeProcessorCount, p.physicalMemory >> 30);
  for (NSScreen *s in NSScreen.screens) printf("a screen of %.0fx%.0f points, %.0f pixels each, up to %ld pictures a second\n", s.frame.size.width, s.frame.size.height, s.backingScaleFactor, s.maximumFramesPerSecond); NSDictionary *b = battery(); printf("%s\n", !b ? "no battery" : [b[@"ExternalConnected"] boolValue] ? "with its cable" : "on its battery");
  printf("\n1. Colours of planes\n%s", run(@[@"self", @"colours"], 20, NULL).UTF8String); printf("\n2. Unpacking\n"); for (NSString *f in films) { int code = 0; printf("%s", run(@[@"self", @"chip", f], 30, &code).UTF8String); if (code >= 1000) printf("  %s: ended by signal %d\n", f.UTF8String, code - 1000); }
  printf("\n3. Rights\n"); for (NSString *f in films) if (![f isEqual:@"h264_4k"]) { rights(@"cold", f); rights(@"lock", f); rights(@"warm", f); } printf("\n4. Power, a film of 1080p with 60 pictures a second\n"); for (int way = 0; way < 4; way++) printf("%s", run(@[@"self", @"power", [@(way) stringValue], [@(seconds) stringValue]], seconds + 20, NULL).UTF8String);
  printf("\nThat was all. Thank you!\n");
} return 0; }
