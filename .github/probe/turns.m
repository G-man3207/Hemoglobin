#import <Cocoa/Cocoa.h>
#import <IOSurface/IOSurface.h>
#import <QuartzCore/QuartzCore.h>
static double now(void) { return NSProcessInfo.processInfo.systemUptime * 1000; }
static int leaves, taken[32], busy[32], beats, made, W, H; static IOSurface *all[32]; static double waited[100000], ages[100000], shownAt[32]; static int waits, aged; static BOOL wants_more; static CALayer *picture; static int front = -1; static double k = 1; static CADisplayLink *link_; static const char *how; static BOOL wants, comes; static int idle, pictures, missed; static double asked, answers[100000]; static int answered; static NSWindow *window;
@interface V : NSView @end
@implementation V
- (BOOL)isFlipped { return NO; }
- (void)beat:(CADisplayLink *)link {
    beats++; if (strchr(how, 'a')) { if (!wants) { if (++idle > 5) link.paused = YES; return; } idle = 0; wants = NO; answers[answered++] = now() - asked; }
    [self draw];
}
- (void)ask {
    wants = YES; asked = now(); idle = 0; if (strchr(how, 'p')) link_.paused = NO; int mine = pictures;
    if (strchr(how, 't')) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 50 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ if (wants && pictures == mine) { missed++; wants = NO; [self draw]; } });
}
- (void)draw {
    pictures++; int used = 0; for (int i = 0; i < 32; i++) if (all[i] && all[i].isInUse) used++; busy[used]++;
    double t = now(); int next = -1;
    for (int r = 0; r < 20 && next < 0; r++) {
        for (int i = 0; i < leaves && next < 0; i++) if (i != front && all[i] && !all[i].isInUse) next = i;
        for (int i = 0; i < leaves && next < 0; i++) if (!all[i]) next = i;
        if (next < 0) usleep(1000);
    }
    if (next < 0) next = (front + 1) % leaves;
    waited[waits++] = now() - t;
    if (!all[next]) { made++; all[next] = [[IOSurface alloc] initWithProperties:@{ IOSurfacePropertyKeyWidth: @(W), IOSurfacePropertyKeyHeight: @(H), IOSurfacePropertyKeyBytesPerElement: @4, IOSurfacePropertyKeyPixelFormat: @((uint32_t)'BGRA') }]; }
    else if (shownAt[next]) ages[aged++] = beats - shownAt[next];
    IOSurface *s = all[next]; [s lockWithOptions:0 seed:nil]; uint8_t *p = s.baseAddress; size_t row = s.bytesPerRow; int at = pictures * 7;
    for (int y = 0; y < H; y++) { uint32_t v = 1 << 23 | ((at + y) & 0x7fff), *q = (uint32_t *)(p + y * row); for (int x = 0; x < W; x++) { int c = (int)(x / (32 * k)); q[x] = c < 24 ? (v >> (23 - c) & 1 ? 0xffffffff : 0xff000000) : 0xffffffff; } }
    [s unlockWithOptions:0 seed:nil];
    [CATransaction begin]; [CATransaction setDisableActions:YES]; picture.contents = s; [CATransaction commit]; front = next; shownAt[next] = beats; taken[next]++;
    if (comes) { comes = NO; [window makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; }
    if (strchr(how, 'a')) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ [self ask]; });
}
@end
static int by(const void *a, const void *b) { double x = *(double *)a - *(double *)b; return x < 0 ? -1 : x > 0; }
int main(int argc, char **argv) { @autoreleasepool {
    leaves = atoi(argv[1]); how = argv[2]; BOOL early = strchr(how, 'e') || strchr(how, 'b'); double seconds = atof(argv[3]); NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(25, 80, 973, 600) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO]; V *v = [V new]; v.wantsLayer = YES; w.contentView = v; k = w.backingScaleFactor; W = 973 * k; H = 600 * k;
    picture = [CALayer new]; picture.opaque = YES; picture.contentsScale = k; picture.frame = NSMakeRect(0, 0, 973, 600); [v.layer addSublayer:picture]; window = w; comes = strchr(how, 'b') != NULL;
    void (^make)(void) = ^{ link_ = [v displayLinkWithTarget:v selector:@selector(beat:)]; if (strchr(how, 'p')) link_.paused = YES; [link_ addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes]; };
    if (early) make(); if (!comes) { [w makeKeyAndOrderFront:nil]; [app activateIgnoringOtherApps:YES]; } if (!early) make(); if (strchr(how, 'a')) { if (comes) [v draw]; else [v ask]; }
    NSRect f = [w convertRectToScreen:NSMakeRect(0, 0, 973, 600)]; fprintf(stderr, "%d %d\n", (int)f.origin.x, (int)(NSScreen.screens[0].frame.size.height - f.origin.y - f.size.height)); fflush(stderr); double begun = now();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, seconds * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        qsort(waited, waits, 8, by); qsort(ages, aged, 8, by);
        qsort(answers, answered, 8, by); printf("  %s: %d pictures (%.0f a second), a beat comes %.1f ms after somebody asks (one of ten after %.1f, at the most %.1f), %d times none within 50 ms\n", how, pictures, pictures * 1000 / (now() - begun), answered ? answers[answered / 2] : 0, answered ? answers[answered * 9 / 10] : 0, answered ? answers[answered - 1] : 0, missed);
        printf("  %d leaves: %d beats in %.1f s (%.0f a second), %d made; a picture waits for a free one %.1f ms in the middle, %.1f for one of ten, %.1f at the most; in use as a beat comes:", leaves, beats, (now() - begun) / 1000, beats * 1000 / (now() - begun), made, waited[waits / 2], waited[waits * 9 / 10], waited[waits - 1]);
        for (int i = 0; i < 32; i++) if (busy[i]) printf(" %d in %d", i, busy[i]); printf("; each comes again after %.0f beats in the middle, %.0f for one of ten\n", aged ? ages[aged / 2] : 0, aged ? ages[aged * 9 / 10] : 0); fflush(stdout); exit(0);
    });
    [app run];
} return 0; }
