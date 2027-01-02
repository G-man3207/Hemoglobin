#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <CoreVideo/CoreVideo.h>
#import <IOSurface/IOSurface.h>
#include <sys/mman.h>
#include <sys/resource.h>
static double used(void) { struct rusage r; getrusage(RUSAGE_SELF, &r); return (r.ru_utime.tv_sec + r.ru_stime.tv_sec) * 1e3 + (r.ru_utime.tv_usec + r.ru_stime.tv_usec) / 1e3; }
static NSString *mode; static int rate = 60, shown, W = 1920, H = 1080; static CALayer *film; static NSMutableArray *all; static uint8_t *from; static double copied; static size_t acrossPx, downPx;
static IOSurfaceRef planes(int w, int h, void *at) {
  int row = (w + 63) & ~63; size_t y = (size_t)row * h, size = y * 3 / 2; NSMutableDictionary *d = [@{ (id)kIOSurfaceWidth: @(w), (id)kIOSurfaceHeight: @(h), (id)kIOSurfacePixelFormat: @('420v'), (id)kIOSurfaceAllocSize: @((size + 16383) & ~16383),
    (id)kIOSurfacePlaneInfo: @[ @{ (id)kIOSurfacePlaneWidth: @(w), (id)kIOSurfacePlaneHeight: @(h), (id)kIOSurfacePlaneBytesPerRow: @(row), (id)kIOSurfacePlaneOffset: @0, (id)kIOSurfacePlaneSize: @(y), (id)kIOSurfacePlaneBytesPerElement: @1 },
      @{ (id)kIOSurfacePlaneWidth: @(w / 2), (id)kIOSurfacePlaneHeight: @(h / 2), (id)kIOSurfacePlaneBytesPerRow: @(row), (id)kIOSurfacePlaneOffset: @(y), (id)kIOSurfacePlaneSize: @(y / 2), (id)kIOSurfacePlaneBytesPerElement: @2 } ] } mutableCopy];
  if (at) d[@"IOSurfaceAddress"] = @((uint64_t)at); return IOSurfaceCreate((__bridge CFDictionaryRef)d);
}
static void tag(IOSurfaceRef s, NSString *how) {
  if ([how isEqual:@"none"]) return;
  NSString *space = [how isEqual:@"srgb"] ? (__bridge id)kCGColorSpaceSRGB : (__bridge id)kCGColorSpaceITUR_709; IOSurfaceSetValue(s, CFSTR("IOSurfaceColorSpace"), (__bridge CFStringRef)space);
  IOSurfaceSetValue(s, CFSTR("IOSurfaceYCbCrMatrix"), kCVImageBufferYCbCrMatrix_ITU_R_709_2); IOSurfaceSetValue(s, CFSTR("CVImageBufferYCbCrMatrix"), kCVImageBufferYCbCrMatrix_ITU_R_709_2);
}
@interface Beat : NSObject @end
@implementation Beat
- (void)beat:(CADisplayLink *)l {
  static double last; double now = l.timestamp; if (now - last < 0.9 / rate) return; last = now; double t = CACurrentMediaTime(); IOSurfaceRef s = NULL;
  if ([mode isEqual:@"wrap"]) s = (__bridge IOSurfaceRef)all[shown % all.count]; else {
    for (id x in all) if (!IOSurfaceIsInUse((__bridge IOSurfaceRef)x)) { s = (__bridge IOSurfaceRef)x; break; } if (!s) s = (__bridge IOSurfaceRef)all[shown % all.count];
    IOSurfaceLock(s, 0, NULL); if ([mode isEqual:@"rgb"]) memcpy(IOSurfaceGetBaseAddress(s), from + (shown % 7) * 64, IOSurfaceGetBytesPerRow(s) * downPx); else memcpy(IOSurfaceGetBaseAddress(s), from + (shown % 7) * 64, (size_t)W * H * 3 / 2); IOSurfaceUnlock(s, 0, NULL); }
  copied += CACurrentMediaTime() - t; [CATransaction begin]; [CATransaction setDisableActions:YES]; film.contents = (__bridge id)s; [CATransaction commit]; shown++;
}
@end
int main(int n, char **v) { @autoreleasepool {
  mode = @(v[1]); double seconds = atof(v[2]); if (n > 3) rate = atoi(v[3]); BOOL patches = [mode isEqual:@"colours"]; NSString *how = patches && n > 4 ? @(v[4]) : @"srgb"; if (!patches && n > 5) { W = atoi(v[4]); H = atoi(v[5]); }
  NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular]; [app finishLaunching];
  NSScreen *screen = NSScreen.screens[0]; double k = screen.backingScaleFactor; NSRect r = NSInsetRect(screen.visibleFrame, 60, 60); NSWindow *w = [[NSWindow alloc] initWithContentRect:r styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
  NSView *view = w.contentView; view.wantsLayer = YES; view.layer.backgroundColor = NSColor.blackColor.CGColor; film = [CALayer layer]; double a = MIN(view.bounds.size.width / 16, view.bounds.size.height / 9); film.frame = CGRectMake(0, 0, floor(a * 16), floor(a * 9)); film.opaque = YES; [view.layer addSublayer:film];
  acrossPx = film.frame.size.width * k; downPx = film.frame.size.height * k; from = malloc((size_t)MAX(acrossPx * downPx * 4, (size_t)W * H * 3 / 2) + 65536); for (size_t i = 0; i < MAX(acrossPx * downPx * 4, (size_t)W * H * 3 / 2) + 65536; i++) from[i] = (i * 2654435761u) >> 25;
  all = [NSMutableArray new];
  if (patches) {
    IOSurfaceRef s = planes(W, H, NULL); tag(s, how); IOSurfaceLock(s, 0, NULL); uint8_t *y = IOSurfaceGetBaseAddressOfPlane(s, 0), *c = IOSurfaceGetBaseAddressOfPlane(s, 1); size_t ry = IOSurfaceGetBytesPerRowOfPlane(s, 0), rc = IOSurfaceGetBytesPerRowOfPlane(s, 1);
    int yuv[8][3] = { {16,128,128}, {235,128,128}, {126,128,128}, {63,102,240}, {173,42,26}, {32,240,118}, {180,90,140}, {80,140,150} }; for (int j = 0; j < H; j++) for (int i = 0; i < W; i++) y[j * ry + i] = yuv[i * 8 / W][0]; for (int j = 0; j < H / 2; j++) for (int i = 0; i < W / 2; i++) { c[j * rc + 2 * i] = yuv[i * 16 / W][1]; c[j * rc + 2 * i + 1] = yuv[i * 16 / W][2]; }
    IOSurfaceUnlock(s, 0, NULL); film.contents = (__bridge id)s; [all addObject:(__bridge id)s];
  } else for (int i = 0; i < 4; i++) {
    IOSurfaceRef s; if ([mode isEqual:@"rgb"]) s = IOSurfaceCreate((__bridge CFDictionaryRef)@{ (id)kIOSurfaceWidth: @(acrossPx), (id)kIOSurfaceHeight: @(downPx), (id)kIOSurfaceBytesPerElement: @4, (id)kIOSurfacePixelFormat: @('BGRA') });
    else if ([mode isEqual:@"wrap"]) { size_t size = ((size_t)W * H * 3 / 2 + 16383) & ~16383; char name[32]; snprintf(name, 32, "/probe%d", i); shm_unlink(name); int fd = shm_open(name, O_RDWR | O_CREAT, 0600); ftruncate(fd, size); void *at = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0); memcpy(at, from + i * 64, size); s = planes(W, H, at); if (s) { IOSurfaceLock(s, 0, NULL); printf("  a surface around our memory: %s, the same bytes: %s\n", IOSurfaceGetBaseAddress(s) == at ? "at our address" : "somewhere else", memcmp(IOSurfaceGetBaseAddress(s), at, 4096) ? "no" : "yes"); IOSurfaceUnlock(s, 0, NULL); } }
    else s = planes(W, H, NULL); if (!s) { printf("  no surface\n"); return 1; } tag(s, @"srgb"); [all addObject:(__bridge id)s]; }
  [w makeKeyAndOrderFront:nil]; [app activateIgnoringOtherApps:YES]; if (!patches) { CADisplayLink *l = [view displayLinkWithTarget:[Beat new] selector:@selector(beat:)]; [l addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes]; }
  double c = used(); NSDate *end = [NSDate dateWithTimeIntervalSinceNow:seconds]; while (end.timeIntervalSinceNow > 0) { @autoreleasepool { NSEvent *e = [app nextEventMatchingMask:NSEventMaskAny untilDate:end inMode:NSDefaultRunLoopMode dequeue:YES]; if (e) [app sendEvent:e]; } }
  if (!patches) printf("  %s: %.1f pictures a second in %zux%zu pixels, copying %.2f ms each, this process %.0f ms a second\n", v[1], shown / seconds, acrossPx, downPx, copied * 1e3 / MAX(shown, 1), (used() - c) / seconds);
} return 0; }
