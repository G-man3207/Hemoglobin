#import <Cocoa/Cocoa.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
static int top; static double from_x, dx, begun, seconds; static double at[20000]; static int place[20000], n; static NSLock *lock;
static double now(void) { return NSProcessInfo.processInfo.systemUptime * 1000; }
static double way(double t) { double k = (t - begun) / 1000 / seconds; if (k < 0 || k > 1) return 0; return k < 0.5 ? k * 2 : 2 - k * 2; }
@interface Eye : NSObject <SCStreamOutput, SCStreamDelegate> @end
@implementation Eye
- (void)stream:(SCStream *)s didStopWithError:(NSError *)e { fprintf(stderr, "ended: %s\n", e.description.UTF8String); }
- (void)stream:(SCStream *)s didOutputSampleBuffer:(CMSampleBufferRef)b ofType:(SCStreamOutputType)t {
    CVImageBufferRef i = CMSampleBufferGetImageBuffer(b); if (!i || n >= 20000) return;
    double when = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(b)) * 1000; CVPixelBufferLockBaseAddress(i, kCVPixelBufferLock_ReadOnly);
    const uint8_t *p = (const uint8_t *)CVPixelBufferGetBaseAddress(i) + top * CVPixelBufferGetBytesPerRow(i); int w = (int)CVPixelBufferGetWidth(i), edge = -1;
    for (int x = w - 1; x > 0; x--) if (p[x * 4] > 200 && p[x * 4 + 1] < 90 && p[x * 4 + 2] > 200) { edge = x; break; }
    CVPixelBufferUnlockBaseAddress(i, kCVPixelBufferLock_ReadOnly); [lock lock]; at[n] = when; place[n++] = edge; [lock unlock];
}
@end
static void mouse(CGEventType t, double x, double y) { CGEventRef e = CGEventCreateMouseEvent(NULL, t, CGPointMake(x, y), 0); CGEventPost(kCGHIDEventTap, e); CFRelease(e); }
static int order(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int argc, char **argv) { @autoreleasepool {
    double x = atof(argv[1]), y = atof(argv[2]), dy = atof(argv[4]); from_x = x; dx = atof(argv[3]); seconds = atof(argv[5]); top = atoi(argv[6]); lock = [NSLock new]; Eye *eye = [Eye new]; __block SCStream *stream; begun = 1e18;
    [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *all, NSError *e) {
        if (!all) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); }
        SCDisplay *d = all.displays.firstObject; SCStreamConfiguration *c = [SCStreamConfiguration new]; c.width = d.width; c.height = d.height; c.pixelFormat = 'BGRA'; c.showsCursor = NO; c.minimumFrameInterval = kCMTimeZero; c.queueDepth = 8;
        stream = [[SCStream alloc] initWithFilter:[[SCContentFilter alloc] initWithDisplay:d excludingWindows:@[]] configuration:c delegate:eye];
        [stream addStreamOutput:eye type:SCStreamOutputTypeScreen sampleHandlerQueue:dispatch_queue_create("eye", NULL) error:nil]; [stream startCaptureWithCompletionHandler:^(NSError *e) { if (e) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); } }];
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
        mouse(kCGEventMouseMoved, x, y); usleep(300000); mouse(kCGEventLeftMouseDown, x, y); usleep(150000); begun = now(); double next = begun;
        while (now() < begun + seconds * 1000) { double k = way(now()); mouse(kCGEventLeftMouseDragged, x + dx * k, y + dy * k); next += 1000 / 120.0; double left = next - now(); if (left > 0) usleep(left * 1000); }
        mouse(kCGEventLeftMouseDragged, x, y); double end = now(); usleep(100000); mouse(kCGEventLeftMouseUp, x, y); usleep(700000);
        [lock lock]; int first = -1, moves = 0, last = 0; double *gaps = calloc(n + 1, 8), *late = calloc(n + 1, 8), was = 0; int g = 0, l = 0;
        for (int i = 0; i < n; i++) { if (place[i] < 0) continue; if (first < 0 || at[i] < begun) { first = place[i]; last = place[i]; continue; } if (at[i] > end + 60) break; if (place[i] != last) { moves++; if (was > 0) gaps[g++] = at[i] - was; was = at[i]; last = place[i]; }
            if (at[i] < end) { double best = 1e9, best_t = 0; for (double t = 0; t < 400; t += 2) { double d = fabs(first + dx * way(at[i] - t) - place[i]); if (d < best - 0.5) { best = d; best_t = t; } } if (best < 4) late[l++] = best_t; } }
        qsort(gaps, g, 8, order); qsort(late, l, 8, order);
        printf("%.0f sizes a second on the screen, %.0f ms apart in the middle, the longest pause %.0f ms, %.0f ms behind the hand in the middle and %.0f at nine tenths (%d pictures)\n", moves / seconds, g ? gaps[g / 2] : 0, g ? gaps[g - 1] : 0, l ? late[l / 2] : -1, l ? late[l * 9 / 10] : -1, n); exit(0);
    });
    [NSApplication.sharedApplication setActivationPolicy:NSApplicationActivationPolicyProhibited]; [NSApp run];
} return 0; }
