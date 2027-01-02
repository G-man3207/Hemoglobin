#define main chip_main
#include "chip.m"
#undef main
static CVPixelBufferRef kept;
static void keep(void *me, void *frame, OSStatus e, VTDecodeInfoFlags flags, CVImageBufferRef b, CMTime at, CMTime lasts) { *(OSStatus *)me = e; if (kept) CFRelease(kept); kept = b ? (CVPixelBufferRef)CFRetain(b) : NULL; }
static VTDecompressionSessionRef open_one(CMFormatDescriptionRef d, OSStatus *said, uint32_t kind, NSDictionary *hues) {
  NSDictionary *want = @{ (id)kCVPixelBufferPixelFormatTypeKey: @(kind), (id)kCVPixelBufferIOSurfacePropertiesKey: @{} }, *how = @{ (id)kVTVideoDecoderSpecification_RequireHardwareAcceleratedVideoDecoder: @YES };
  VTDecompressionOutputCallbackRecord to = { keep, said }; VTDecompressionSessionRef s = NULL; OSStatus e = VTDecompressionSessionCreate(NULL, d, (__bridge CFDictionaryRef)how, (__bridge CFDictionaryRef)want, &to, &s); if (e) { printf("  no session: %d\n", (int)e); return NULL; }
  if (hues) { e = VTSessionSetProperty(s, kVTDecompressionPropertyKey_PixelTransferProperties, (__bridge CFDictionaryRef)hues); if (e) printf("  the session takes no colours: %d\n", (int)e); }
  return s;
}
static NSString *tag(CVPixelBufferRef b, CFStringRef k) { CFTypeRef x = CVBufferCopyAttachment(b, k, NULL); return x ? CFBridgingRelease(x) : @"-"; }
static void patches(CVPixelBufferRef b, const char *name) {
  if (!b) { printf("  %-34s nothing\n", name); return; }
  CVPixelBufferLockBaseAddress(b, kCVPixelBufferLock_ReadOnly); int deep = CVPixelBufferGetPixelFormatType(b) != kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange; size_t w = CVPixelBufferGetWidth(b), h = CVPixelBufferGetHeight(b);
  printf("  %-34s", name);
  for (int i = 0; i < 8; i++) { size_t x = (2 * i + 1) * w / 16, y = h / 2; int l, u, v; const uint8_t *p = CVPixelBufferGetBaseAddressOfPlane(b, 0), *q = CVPixelBufferGetBaseAddressOfPlane(b, 1); size_t r = CVPixelBufferGetBytesPerRowOfPlane(b, 0), t = CVPixelBufferGetBytesPerRowOfPlane(b, 1);
    if (deep) { l = ((const uint16_t *)(p + y * r))[x] >> 8; u = ((const uint16_t *)(q + y / 2 * t))[x / 2 * 2] >> 8; v = ((const uint16_t *)(q + y / 2 * t))[x / 2 * 2 + 1] >> 8; } else { l = p[y * r + x]; u = q[y / 2 * t + x / 2 * 2]; v = q[y / 2 * t + x / 2 * 2 + 1]; }
    double Y = 1.1644 * (l - 16), U = u - 128, V = v - 128; int R = lrint(Y + 1.7927 * V), G = lrint(Y - 0.2132 * U - 0.5329 * V), B = lrint(Y + 2.1124 * U);
    printf(" %d,%d,%d(%d,%d,%d)", l, u, v, R < 0 ? 0 : R > 255 ? 255 : R, G < 0 ? 0 : G > 255 ? 255 : G, B < 0 ? 0 : B > 255 ? 255 : B); }
  CVPixelBufferUnlockBaseAddress(b, kCVPixelBufferLock_ReadOnly); printf(" | %s %s %s\n", tag(b, kCVImageBufferColorPrimariesKey).UTF8String, tag(b, kCVImageBufferTransferFunctionKey).UTF8String, tag(b, kCVImageBufferYCbCrMatrixKey).UTF8String);
}
static CMFormatDescriptionRef tell_hues(Film f) {
  const char *h = getenv("HUES"); if (!h) return describe(f); CMFormatDescriptionRef d = NULL;
  OSStatus e = CMVideoFormatDescriptionCreate(NULL, 'hvc1', f.w, f.h, (__bridge CFDictionaryRef)@{ (id)kCMFormatDescriptionExtension_SampleDescriptionExtensionAtoms: @{ @"hvcC": f.setup }, (id)kCMFormatDescriptionExtension_ColorPrimaries: (id)kCMFormatDescriptionColorPrimaries_ITU_R_2020,
    (id)kCMFormatDescriptionExtension_TransferFunction: (id)(!strcmp(h, "hlg") ? kCMFormatDescriptionTransferFunction_ITU_R_2100_HLG : kCMFormatDescriptionTransferFunction_SMPTE_ST_2084_PQ), (id)kCMFormatDescriptionExtension_YCbCrMatrix: (id)kCMFormatDescriptionYCbCrMatrix_ITU_R_2020 }, &d);
  if (e) printf("  no description with colours: %d\n", (int)e); return d;
}
int main(int n, char **v) { @autoreleasepool {
  setvbuf(stdout, NULL, _IONBF, 0); Film f = load(v[2]); VTRegisterSupplementalVideoDecoderIfAvailable('hvc1'); printf("  hvc1 by a chip: %s\n", VTIsHardwareDecodeSupported('hvc1') ? "yes" : "no"); CMFormatDescriptionRef d = tell_hues(f); if (!d) return 4; OSStatus said = 0;
  if (n > 3) { char *why = NULL; NSString *r = [NSString stringWithContentsOfFile:@(v[3]) encoding:NSUTF8StringEncoding error:nil]; int e = sandbox_init(r.UTF8String, 0, &why); printf("  locked in: %d %s\n", e, why ?: ""); }
  if (!strcmp(v[1], "open")) {
    for (int skip = 0; skip < 2; skip++) {
      VTDecompressionSessionRef s = open_one(d, &said, '420v', nil); if (!s) return 5; uint32_t from = 0; for (uint32_t i = 1; i < f.count && !from; i++) if (f.keys[i] & 1) from = i;
      printf("  %s, from packet %u at %.3f s:", skip ? "without those that lead up to it" : "all of them", from, f.times[from]); int good = 0, bad = 0;
      for (uint32_t i = from; i < f.count && i < from + 30; i++) { const uint8_t *p = f.data[i].bytes; size_t at = 0, end = f.data[i].length; int kind = -1; while (at + 6 < end) { uint32_t size = CFSwapInt32BigToHost(*(uint32_t *)(p + at)); int k = p[at + 4] >> 1 & 63; if (k < 32) { kind = k; break; } at += 4 + size; }
        if (skip && (kind == 8 || kind == 9)) { printf(" [%.3f: %d left out]", f.times[i], kind); continue; }
        said = 1; OSStatus e = put(s, d, f.data[i], f.times[i], 0); if (!e && !said && kept) good++; else bad++; if (i < from + 10) printf(" [%.3f: %d %s %d %d]", f.times[i], kind, kept ? "made" : "nothing", (int)e, (int)said); }
      printf(" good %d, bad %d\n", good, bad); VTDecompressionSessionInvalidate(s); CFRelease(s);
    }
    return 0;
  }
  NSDictionary *hd = @{ (id)kVTPixelTransferPropertyKey_DestinationColorPrimaries: (id)kCVImageBufferColorPrimaries_ITU_R_709_2, (id)kVTPixelTransferPropertyKey_DestinationTransferFunction: (id)kCVImageBufferTransferFunction_ITU_R_709_2, (id)kVTPixelTransferPropertyKey_DestinationYCbCrMatrix: (id)kCVImageBufferYCbCrMatrix_ITU_R_709_2 };
  struct { const char *name; uint32_t kind; NSDictionary *hues; } ways[] = { { "as it is, 10 bits", 'x420', nil }, { "as it is, 8 bits", '420v', nil }, { "with the colours of HD, 8 bits", '420v', hd } };
  for (int k = 0; k < 3; k++) { VTDecompressionSessionRef s = open_one(d, &said, ways[k].kind, ways[k].hues); if (!s) continue; double t = now(); OSStatus e = put(s, d, f.data[0], f.times[0], 0); double took = now() - t; if (e || said) printf("  %s: %d %d\n", ways[k].name, (int)e, (int)said); patches(kept, ways[k].name); t = now(); int made = 0; for (uint32_t i = 1; i < f.count; i++) { put(s, d, f.data[i], f.times[i], 0); if (kept) made++; } printf("    the first after %.1f ms, then %.2f ms each, %d made\n", took, (now() - t) / (f.count - 1), made); VTDecompressionSessionInvalidate(s); CFRelease(s); }
  VTDecompressionSessionRef s = open_one(d, &said, 'x420', nil); if (!s) return 5; put(s, d, f.data[0], f.times[0], 0); if (!kept) return 6; CVPixelBufferRef from = (CVPixelBufferRef)CFRetain(kept), to = NULL; VTPixelTransferSessionRef x = NULL; OSStatus e = VTPixelTransferSessionCreate(NULL, &x); printf("  a session that only turns colours: %d\n", (int)e); if (!x) return 7;
  CVPixelBufferCreate(NULL, CVPixelBufferGetWidth(from), CVPixelBufferGetHeight(from), '420v', (__bridge CFDictionaryRef)@{ (id)kCVPixelBufferIOSurfacePropertiesKey: @{} }, &to); VTSessionSetProperties(x, (__bridge CFDictionaryRef)hd); double t = now(); e = VTPixelTransferSessionTransferImage(x, from, to); printf("  %d after %.1f ms\n", (int)e, now() - t); patches(e ? NULL : to, "by that");
  t = now(); for (int i = 0; i < 30; i++) VTPixelTransferSessionTransferImage(x, from, to); printf("    %.2f ms each, %.2f of this process\n", (now() - t) / 30, used() / 30);
  return 0;
} }
