#import <Foundation/Foundation.h>
#import <VideoToolbox/VideoToolbox.h>
#import <IOSurface/IOSurface.h>
#import <CommonCrypto/CommonDigest.h>
#include <sys/resource.h>
#include <mach/mach_time.h>
extern int sandbox_init(const char *rules, uint64_t flags, char **why);
typedef struct { uint32_t code, w, h, count; NSData *setup; NSData * __strong *data; uint32_t *keys; double *times; } Film;
static double now(void) { static mach_timebase_info_data_t b; if (!b.denom) mach_timebase_info(&b); return (double)mach_absolute_time() * b.numer / b.denom / 1e6; }
static double used(void) { struct rusage r; getrusage(RUSAGE_SELF, &r); return (r.ru_utime.tv_sec + r.ru_stime.tv_sec) * 1e3 + (r.ru_utime.tv_usec + r.ru_stime.tv_usec) / 1e3; }
static Film load(const char *path) {
  NSData *d = [NSData dataWithContentsOfFile:@(path)]; const uint8_t *p = d.bytes; Film f = {0}; uint32_t n; if (!d) { printf("no file %s\n", path); exit(2); }
  f.code = CFSwapInt32BigToHost(*(uint32_t *)p); memcpy(&f.w, p + 4, 4); memcpy(&f.h, p + 8, 4); memcpy(&n, p + 12, 4); f.setup = [NSData dataWithBytes:p + 16 length:n]; p += 16 + n; memcpy(&f.count, p, 4); p += 4;
  f.data = (NSData * __strong *)calloc(f.count, sizeof(NSData *)); f.keys = calloc(f.count, 4); f.times = calloc(f.count, 8);
  for (uint32_t i = 0; i < f.count; i++) { memcpy(&f.keys[i], p, 4); memcpy(&f.times[i], p + 4, 8); memcpy(&n, p + 12, 4); f.data[i] = [NSData dataWithBytes:p + 16 length:n]; p += 16 + n; }
  return f;
}
static CMFormatDescriptionRef describe(Film f) {
  NSString *box = f.code == 'avc1' ? @"avcC" : f.code == 'hvc1' || f.code == 'hev1' ? @"hvcC" : f.code == 'vp09' ? @"vpcC" : @"av1C"; CMFormatDescriptionRef d = NULL;
  OSStatus e = CMVideoFormatDescriptionCreate(NULL, f.code == 'hev1' ? 'hvc1' : f.code, f.w, f.h, (__bridge CFDictionaryRef)@{ (id)kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms: @{ box: f.setup } }, &d);
  if (e) printf("  no description: %d\n", (int)e); return d;
}
typedef struct { int made, failed, dropped, planes; OSStatus last; uint32_t kind, surface; size_t w, h, row; double copied; int sums; uint8_t *room; } Out;
static void got(void *me, void *frame, OSStatus e, VTDecodeInfoFlags flags, CVImageBufferRef b, CMTime at, CMTime lasts) {
  Out *o = me; if (e) { o->failed++; o->last = e; return; } if (!b) { o->dropped++; return; }
  o->made++; o->kind = CVPixelBufferGetPixelFormatType(b); o->w = CVPixelBufferGetWidth(b); o->h = CVPixelBufferGetHeight(b); o->planes = (int)CVPixelBufferGetPlaneCount(b); IOSurfaceRef s = CVPixelBufferGetIOSurface(b); o->surface = s ? IOSurfaceGetID(s) : 0;
  double t = now(); CVPixelBufferLockBaseAddress(b, kCVPixelBufferLock_ReadOnly); size_t to = 0; if (!o->room) o->room = malloc(o->w * o->h * 4 + 4096);
  size_t deep = o->kind == 'x420' || o->kind == 'xf20' ? 2 : 1;
  for (int k = 0; k < o->planes; k++) { const uint8_t *p = CVPixelBufferGetBaseAddressOfPlane(b, k); size_t row = CVPixelBufferGetBytesPerRowOfPlane(b, k), h = CVPixelBufferGetHeightOfPlane(b, k), w = CVPixelBufferGetWidthOfPlane(b, k) * deep * (k ? 2 : 1); if (!k) o->row = row;
    for (size_t y = 0; y < h; y++) { memcpy(o->room + to, p + y * row, w); to += w; } }
  CVPixelBufferUnlockBaseAddress(b, kCVPixelBufferLock_ReadOnly); o->copied += now() - t;
  if (o->sums) { uint8_t m[16]; CC_MD5(o->room, (CC_LONG)to, m); printf("SUM %.4f ", CMTimeGetSeconds(at)); for (int i = 0; i < 16; i++) printf("%02x", m[i]); printf("\n"); }
}
static VTDecompressionSessionRef begin(CMFormatDescriptionRef d, Out *o, int chip, int deep) {
  NSDictionary *how = chip == 1 ? @{ (id)kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder: @YES } : chip == 0 ? @{ (id)kVTVideoDecoderSpecification_EnableHardwareAcceleratedVideoDecoder: @NO } : @{};
  NSDictionary *want = @{ (id)kCVPixelBufferPixelFormatTypeKey: @(deep ? kCVPixelFormatType_420YpCbCr10BiPlanarVideoRange : kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange), (id)kCVPixelBufferIOSurfacePropertiesKey: @{} };
  VTDecompressionOutputCallbackRecord to = { got, o }; VTDecompressionSessionRef s = NULL; double t = now();
  OSStatus e = VTDecompressionSessionCreate(NULL, d, (__bridge CFDictionaryRef)how, (__bridge CFDictionaryRef)want, &to, &s); CFTypeRef hard = NULL; if (s) VTSessionCopyProperty(s, kVTDecompressionPropertyKey_UsingHardwareAcceleratedVideoDecoder, NULL, &hard);
  printf("  session%s: %d after %.1f ms, by a chip: %s\n", chip == 1 ? " that wants a chip" : chip == 0 ? " without one" : "", (int)e, now() - t, hard ? (CFBooleanGetValue(hard) ? "yes" : "no") : "doesn't say"); return s;
}
static OSStatus put(VTDecompressionSessionRef s, CMFormatDescriptionRef d, NSData *x, double at, int aside) {
  CMBlockBufferRef b = NULL; CMSampleBufferRef m = NULL; size_t n = x.length; CMBlockBufferCreateWithMemoryBlock(NULL, NULL, n, NULL, NULL, 0, n, kCMBlockBufferAssureMemoryNowFlag, &b); CMBlockBufferReplaceDataBytes(x.bytes, b, 0, n);
  CMSampleTimingInfo t = { kCMTimeInvalid, CMTimeMakeWithSeconds(at, 90000), kCMTimeInvalid }; OSStatus e = CMSampleBufferCreateReady(NULL, b, d, 1, 1, &t, 1, &n, &m); if (e) { CFRelease(b); return e; }
  e = VTDecompressionSessionDecodeFrame(s, m, aside ? kVTDecodeFrame_EnableAsynchronousDecompression : 0, NULL, NULL); CFRelease(m); CFRelease(b); return e;
}
static void say(Out *o, const char *what) { char k[5] = { o->kind >> 24, o->kind >> 16, o->kind >> 8, o->kind, 0 }; printf("  %s: %d made, %d failed (last %d), %d dropped; %s %zux%zu, %d planes, %zu bytes a row, surface %s, copying the planes %.2f ms each\n", what, o->made, o->failed, (int)o->last, o->dropped, k, o->w, o->h, o->planes, o->row, o->surface ? "yes" : "no", o->made ? o->copied / o->made : 0); }
int main(int n, char **v) { @autoreleasepool {
  setvbuf(stdout, NULL, _IONBF, 0);
  if (n < 2) { for (NSNumber *c in @[@'avc1', @'hvc1', @'vp09', @'av01']) { uint32_t x = c.unsignedIntValue; VTRegisterSupplementalVideoDecoderIfAvailable(x); printf("  %c%c%c%c by a chip: %s\n", x >> 24, x >> 16, x >> 8, x, VTIsHardwareDecodeSupported(x) ? "yes" : "no"); } return 0; }
  Film f = load(v[1]); const char *mode = n > 2 ? v[2] : "plain"; Film other = {0}; if (n > 3) other = load(v[3]); int deep = getenv("DEEP") != NULL;
  VTRegisterSupplementalVideoDecoderIfAvailable(f.code);
  if (getenv("LOCK")) { NSString *r = [NSString stringWithContentsOfFile:@(getenv("LOCK")) encoding:NSUTF8StringEncoding error:nil]; char *why = NULL; int e = sandbox_init(r.UTF8String, 0, &why); if (e) { printf("  locked in: %d %s\n", e, why ?: ""); return 3; } }
  CMFormatDescriptionRef d = describe(f); if (!d) return 4; Out o = {0}; uint32_t most = getenv("MOST") ? atoi(getenv("MOST")) : f.count; if (most > f.count) most = f.count;
  if (!strcmp(mode, "plain") || !strcmp(mode, "sum")) {
    if (!strcmp(mode, "plain") && !getenv("LOCK")) { Out x = {0}; VTDecompressionSessionRef s = begin(d, &x, 1, deep); if (s) { VTDecompressionSessionInvalidate(s); CFRelease(s); } }
    if (!strcmp(mode, "sum")) o.sums = 1;
    VTDecompressionSessionRef s = begin(d, &o, 2, deep); if (!s) return 5; double t = now(), c = used(), worst = 0; OSStatus e = 0;
    for (uint32_t i = 0; i < most; i++) { double a = now(); OSStatus x = put(s, d, f.data[i], f.times[i], 0); if (x) e = x; double b = now() - a; if (b > worst) worst = b; if (i == 0) printf("  the first picture after %.1f ms\n", b); }
    double w = now() - t, own = used() - c; say(&o, "one after the other"); printf("  %.2f ms a picture (longest %.1f), %.2f ms of this process, last error %d\n", w / most, worst, own / most, (int)e);
    if (o.sums) return 0;
    Out p = {0}; VTDecompressionSessionRef q = begin(d, &p, 2, deep); t = now(); c = used(); for (uint32_t i = 0; i < most; i++) put(q, d, f.data[i], f.times[i], 1); double sent = now() - t; VTDecompressionSessionWaitForAsynchronousFrames(q);
    printf("  many at a time: %.2f ms a picture, sending takes %.2f, %d made\n", (now() - t) / most, sent / most, p.made);
    VTDecompressionSessionInvalidate(s); VTDecompressionSessionInvalidate(q);
  } else if (!strcmp(mode, "broken")) {
    srandom(7); const char *ways[] = { "a byte is wrong", "cut in half", "all zeros", "empty", "noise", "another film's" };
    for (int k = 0; k < 6; k++) { Out x = {0}; VTDecompressionSessionRef s = begin(d, &x, 2, deep); if (!s) return 5; int refused = 0, after = 0; OSStatus e = 0, first = 0;
      for (uint32_t i = 0; i < most; i++) { NSMutableData *m = [f.data[i] mutableCopy]; int bad = i % 10 == 5;
        if (bad) switch (k) { case 0: ((uint8_t *)m.mutableBytes)[m.length / 2] ^= 0xFF; break; case 1: m.length /= 2; break; case 2: memset(m.mutableBytes, 0, m.length); break; case 3: m.length = 0; break; case 4: for (size_t j = 0; j < m.length; j++) ((uint8_t *)m.mutableBytes)[j] = random(); break; default: m = [NSMutableData dataWithBytes:v[0] length:strlen(v[0])]; }
        int had = x.made; e = m.length ? put(s, d, m, f.times[i], 0) : put(s, d, [NSData dataWithBytes:"" length:0], f.times[i], 0); if (e) { refused++; if (!first) first = e; } if (!bad && i > 5 && x.made > had) after++; }
      printf("  every tenth packet, %s: %d of %u made, %d failed (last %d), %d calls refused (first %d), %d good ones made after the first bad one\n", ways[k], x.made, most, x.failed, (int)x.last, refused, (int)first, after); VTDecompressionSessionInvalidate(s); CFRelease(s); }
  } else if (!strcmp(mode, "jump")) {
    VTDecompressionSessionRef s = begin(d, &o, 2, deep); if (!s) return 5; for (uint32_t i = 0; i < most / 3; i++) put(s, d, f.data[i], f.times[i], 1);
    double t = now(); VTDecompressionSessionWaitForAsynchronousFrames(s); printf("  waiting for what is on its way: %.1f ms\n", now() - t); uint32_t key = 0; for (uint32_t i = f.count - 1; i > 0; i--) if (f.keys[i] & 1) { key = i; break; }
    t = now(); int had = o.made; OSStatus e = put(s, d, f.data[key], f.times[key], 0); printf("  a jump to packet %u in the same session: %d, %d picture after %.1f ms\n", key, (int)e, o.made - had, now() - t);
    had = o.made; e = put(s, d, f.data[key > 3 ? key - 2 : 2], 0, 0); printf("  a packet whose others are missing: %d, %d picture, %d failed (%d)\n", (int)e, o.made - had, o.failed, (int)o.last); t = now(); VTDecompressionSessionInvalidate(s); printf("  the end takes %.1f ms\n", now() - t);
  } else if (!strcmp(mode, "sizes") && n > 3) {
    VTDecompressionSessionRef s = begin(d, &o, 2, deep); if (!s) return 5; for (uint32_t i = 0; i < 12; i++) put(s, d, f.data[i], f.times[i], 0); say(&o, "before"); CMFormatDescriptionRef e = describe(other); printf("  the session takes the other description: %s\n", VTDecompressionSessionCanAcceptFormatDescription(s, e) ? "yes" : "no");
    Out *p = &o; int had = o.made; OSStatus x = 0; for (uint32_t i = 0; i < 12; i++) { OSStatus y = put(s, d, other.data[i], other.times[i], 0); if (y) x = y; } printf("  other packets under the old description: %d made, last %d\n", o.made - had, (int)x); say(p, "then");
    had = o.made; x = 0; for (uint32_t i = 0; i < 12; i++) { OSStatus y = put(s, e, other.data[i], other.times[i], 0); if (y) x = y; } printf("  under the new one in the same session: %d made, last %d\n", o.made - had, (int)x); say(p, "after"); Out q = {0}; double t = now(); VTDecompressionSessionRef z = begin(e, &q, 2, deep); if (z) put(z, e, other.data[0], 0, 0); printf("  a new session with its first picture: %.1f ms, %d made\n", now() - t, q.made);
  }
  return 0;
} }
