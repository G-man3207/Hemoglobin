#import <Cocoa/Cocoa.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
static int X, Y, W, H; static double sum = -1, seen_at; static double begun; static uint64_t last_hash; static NSLock *lock;
static double now(void) { return NSProcessInfo.processInfo.systemUptime * 1000; }
@interface Eye : NSObject <SCStreamOutput, SCStreamDelegate> @end
@implementation Eye
- (void)stream:(SCStream *)s didStopWithError:(NSError *)e { fprintf(stderr, "ended: %s\n", e.description.UTF8String); }
- (void)stream:(SCStream *)s didOutputSampleBuffer:(CMSampleBufferRef)b ofType:(SCStreamOutputType)t {
    CVImageBufferRef i = CMSampleBufferGetImageBuffer(b); if (!i) return;
    double at = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(b)) * 1000; CVPixelBufferLockBaseAddress(i, kCVPixelBufferLock_ReadOnly);
    const uint8_t *p = CVPixelBufferGetBaseAddress(i); size_t row = CVPixelBufferGetBytesPerRow(i); uint64_t h = 1469598103934665603ull;
    for (int y = Y; y < Y + H; y++) for (int x = X; x < X + W; x++) { h ^= p[y * row + x * 4 + 1] >> 3; h *= 1099511628211ull; }
    CVPixelBufferUnlockBaseAddress(i, kCVPixelBufferLock_ReadOnly);
    [lock lock]; if (h != last_hash) { last_hash = h; if (begun > 0 && at > begun && seen_at == 0) seen_at = at; } [lock unlock];
}
@end
static void mouse(CGEventType t, double x, double y) { CGEventRef e = CGEventCreateMouseEvent(NULL, t, CGPointMake(x, y), 0); CGEventPost(kCGHIDEventTap, e); CFRelease(e); }
static void act(const char *how, int n) {
    double x = X + W / 2.0, y = Y + H / 2.0;
    if (!strcmp(how, "key")) { for (int down = 1; down >= 0; down--) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, 0, down); CGEventSetFlags(e, 0); CGEventPost(kCGHIDEventTap, e); CFRelease(e); } }
    else if (!strcmp(how, "click")) { mouse(kCGEventLeftMouseDown, x, y); mouse(kCGEventLeftMouseUp, x, y); }
    else if (!strcmp(how, "over")) mouse(kCGEventMouseMoved, n % 2 ? X - 30 : x, y);
    else { CGEventRef e = CGEventCreateScrollWheelEvent2(NULL, kCGScrollEventUnitLine, 1, n % 2 ? 3 : -3, 0, 0); CGEventPost(kCGHIDEventTap, e); CFRelease(e); }
}
static int order(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int argc, char **argv) { @autoreleasepool {
    X = atoi(argv[1]); Y = atoi(argv[2]); W = atoi(argv[3]); H = atoi(argv[4]); int times = atoi(argv[5]); lock = [NSLock new]; Eye *eye = [Eye new]; __block SCStream *stream;
    [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *all, NSError *e) {
        if (!all) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); }
        SCDisplay *d = all.displays.firstObject; SCStreamConfiguration *c = [SCStreamConfiguration new]; c.width = d.width; c.height = d.height; c.pixelFormat = 'BGRA'; c.showsCursor = NO; c.minimumFrameInterval = kCMTimeZero; c.queueDepth = 8;
        stream = [[SCStream alloc] initWithFilter:[[SCContentFilter alloc] initWithDisplay:d excludingWindows:@[]] configuration:c delegate:eye];
        [stream addStreamOutput:eye type:SCStreamOutputTypeScreen sampleHandlerQueue:dispatch_queue_create("eye", NULL) error:nil]; [stream startCaptureWithCompletionHandler:^(NSError *e) { if (e) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); } }];
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
        for (int k = 6; k < argc; k++) { double took[400]; int n = 0, lost = 0; const char *how = argv[k];
            if (strcmp(how, "over")) mouse(kCGEventMouseMoved, X + W / 2.0, Y + H / 2.0); else mouse(kCGEventMouseMoved, X - 30, Y + H / 2.0);
            usleep(900000);
            for (int i = 0; i < times; i++) {
                [lock lock]; seen_at = 0; begun = now(); [lock unlock]; double from = begun; act(how, i);
                double at = 0; for (int w = 0; w < 500 && at == 0; w++) { usleep(1000); [lock lock]; at = seen_at; [lock unlock]; }
                [lock lock]; begun = 0; [lock unlock]; if (at > 0) took[n++] = at - from; else lost++;
                usleep(350000 + arc4random_uniform(150000));
            }
            qsort(took, n, 8, order);
            if (n) printf("%s: %.0f ms in the middle, quarters %.0f and %.0f, ends %.0f and %.0f, %d times%s\n", how, took[n / 2], took[n / 4], took[n * 3 / 4], took[0], took[n - 1], n, lost ? [NSString stringWithFormat:@", %d times nothing", lost].UTF8String : ""); else printf("%s: nothing seen\n", how);
            fflush(stdout); }
        exit(0);
    });
    [NSApplication.sharedApplication setActivationPolicy:NSApplicationActivationPolicyProhibited]; [NSApp run];
} return 0; }
