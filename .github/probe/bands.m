#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <IOSurface/IOSurface.h>
static int N, W = 1100, H = 700, Y = 360, beats, turn, hit; static BOOL ours; static IOSurfaceRef pair[64][2], small[2]; static CALayer *band[64], *over;
static IOSurfaceRef make(int w, int h) { return IOSurfaceCreate((__bridge CFDictionaryRef)@{ (id)kIOSurfaceWidth: @(w), (id)kIOSurfaceHeight: @(h), (id)kIOSurfaceBytesPerElement: @4, (id)kIOSurfacePixelFormat: @((uint32_t)'BGRA') }); }
static void fill(IOSurfaceRef s, int from) { IOSurfaceLock(s, 0, NULL); uint8_t *p = IOSurfaceGetBaseAddress(s); size_t row = IOSurfaceGetBytesPerRow(s); int h = (int)IOSurfaceGetHeight(s), w = (int)IOSurfaceGetWidth(s);
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) ((uint32_t *)(p + y * row))[x] = 0xFFFFFFFF - ((from + y) / 4 % 64) * 0x10101; IOSurfaceUnlock(s, 0, NULL); }
static void square(IOSurfaceRef s, int top, int at) { IOSurfaceLock(s, 0, NULL); uint8_t *p = IOSurfaceGetBaseAddress(s); size_t row = IOSurfaceGetBytesPerRow(s); int w = (int)IOSurfaceGetWidth(s);
    for (int y = top; y < top + 80; y++) for (int x = 0; x < w; x++) ((uint32_t *)(p + y * row))[x] = x >= at && x < at + 80 ? 0xFFCC3333 : 0xFFFFFFFF; IOSurfaceUnlock(s, 0, NULL); }
@interface D : NSObject <NSApplicationDelegate> @property NSWindow *w; @end
@implementation D
- (void)beat:(id)x {
    beats++; if (!N) return; turn ^= 1; IOSurfaceRef s = N < 0 ? small[turn] : pair[hit][turn];
    if (N < 0) square(s, 0, beats * 4 % 80); else square(s, Y - H * hit / N, beats * 4 % (W - 80));
    [CATransaction begin]; [CATransaction setDisableActions:YES]; (N < 0 ? over : band[hit]).contents = (__bridge id)s; [CATransaction commit];
}
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    NSWindowStyleMask m = NSWindowStyleMaskTitled | (ours ? NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable | NSWindowStyleMaskFullSizeContentView : 0);
    NSWindow *w = self.w = [[NSWindow alloc] initWithContentRect:NSMakeRect(25, 60, W, H) styleMask:m backing:NSBackingStoreBuffered defer:NO];
    if (ours) { w.titleVisibility = NSWindowTitleHidden; w.titlebarAppearsTransparent = YES; w.titlebarSeparatorStyle = NSTitlebarSeparatorStyleNone; w.toolbar = [[NSToolbar alloc] initWithIdentifier:@"x"]; w.toolbarStyle = NSWindowToolbarStyleUnifiedCompact; w.colorSpace = NSColorSpace.sRGBColorSpace; }
    NSView *v = w.contentView; v.wantsLayer = YES; int k = N > 0 ? N : 1;
    for (int i = 0; i < k; i++) { int y0 = H * i / k, y1 = H * (i + 1) / k; if (y0 <= Y && y1 >= Y + 80) hit = i; CALayer *l = [CALayer layer]; l.opaque = YES; l.frame = CGRectMake(0, H - y1, W, y1 - y0); for (int j = 0; j < 2; j++) { pair[i][j] = make(W, y1 - y0); fill(pair[i][j], y0); } l.contents = (__bridge id)pair[i][0]; band[i] = l; [v.layer addSublayer:l]; }
    if (N < 0) { for (int j = 0; j < 2; j++) small[j] = make(160, 80); over = [CALayer layer]; over.opaque = YES; over.frame = CGRectMake(300, H - Y - 80, 160, 80); [v.layer addSublayer:over]; }
    [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; CADisplayLink *l = [v displayLinkWithTarget:self selector:@selector(beat:)]; [l addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
}
@end
int main(int c, char **v) { @autoreleasepool { N = atoi(v[1]); double s = atof(v[2]); ours = c > 3; NSApplication *a = NSApplication.sharedApplication; a.activationPolicy = NSApplicationActivationPolicyRegular; D *d = [D new]; a.delegate = d;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, s * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ printf("  %d beats in %.0f s\n", beats, s); exit(0); }); [a run]; } }
