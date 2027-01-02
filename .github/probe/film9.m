#import <Cocoa/Cocoa.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
#import <spawn.h>
extern char **environ;
typedef struct { double at; void *pixels; size_t w, h, row; } Shot;
static Shot shots[600]; static int count, most = 60; static double seen[4000]; static int seen_n; static double begun, mx, my; static bool is_down, keeps; static uint64_t last_hash; static NSLock *lock;
static double now(void) { return NSProcessInfo.processInfo.systemUptime * 1000; }
@interface Eye : NSObject <SCStreamOutput, SCStreamDelegate> @end
@implementation Eye
- (void)stream:(SCStream *)s didStopWithError:(NSError *)e { fprintf(stderr, "ended: %s\n", e.description.UTF8String); }
- (void)stream:(SCStream *)s didOutputSampleBuffer:(CMSampleBufferRef)b ofType:(SCStreamOutputType)t {
    CVImageBufferRef i = CMSampleBufferGetImageBuffer(b); if (!i) return;
    double at = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(b)) * 1000; CVPixelBufferLockBaseAddress(i, kCVPixelBufferLock_ReadOnly);
    const uint8_t *p = CVPixelBufferGetBaseAddress(i); size_t row = CVPixelBufferGetBytesPerRow(i), w = CVPixelBufferGetWidth(i), h = CVPixelBufferGetHeight(i); uint64_t sum = 1469598103934665603ull;
    for (size_t y = 0; y < h; y++) { const uint64_t *q = (const uint64_t *)(p + y * row); for (size_t x = 0; x < w / 2; x++) { sum ^= q[x] & 0x00F8F8F800F8F8F8ull; sum *= 1099511628211ull; } }
    [lock lock];
    if (sum != last_hash) { last_hash = sum;
        if (begun > 0 && at > begun) { if (seen_n < 4000) seen[seen_n++] = at;
            if (keeps && count < most) { void *copy = malloc(row * h); memcpy(copy, p, row * h); shots[count++] = (Shot){at, copy, w, h, row}; } } }
    [lock unlock]; CVPixelBufferUnlockBaseAddress(i, kCVPixelBufferLock_ReadOnly);
}
@end
static void mouse(CGEventType t, double x, double y) { mx = x; my = y; CGEventRef e = CGEventCreateMouseEvent(NULL, t, CGPointMake(x, y), 0); if (t != kCGEventMouseMoved) CGEventSetIntegerValueField(e, kCGMouseEventClickState, 1); CGEventSetFlags(e, 0); CGEventPost(kCGHIDEventTap, e); CFRelease(e); }
static void key(int code, const char *with) {
    CGEventFlags f = 0; if (strstr(with, "cmd")) f |= kCGEventFlagMaskCommand; if (strstr(with, "shift")) f |= kCGEventFlagMaskShift; if (strstr(with, "alt")) f |= kCGEventFlagMaskAlternate; if (strstr(with, "ctrl")) f |= kCGEventFlagMaskControl;
    for (int down = 1; down >= 0; down--) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, code, down); CGEventSetFlags(e, f); CGEventPost(kCGHIDEventTap, e); CFRelease(e); }
}
static void mark(void) { [lock lock]; begun = now(); seen_n = 0; for (int i = 0; i < count; i++) free(shots[i].pixels); count = 0; [lock unlock]; }
static void glide(double x, double y, double ms) {
    double x0 = mx, y0 = my, from = now(), next = from;
    while (now() < from + ms) { double k = (now() - from) / ms; mouse(is_down ? kCGEventLeftMouseDragged : kCGEventMouseMoved, x0 + (x - x0) * k, y0 + (y - y0) * k); next += 1000 / 120.0; double left = next - now(); if (left > 0) usleep(left * 1000); }
    mouse(is_down ? kCGEventLeftMouseDragged : kCGEventMouseMoved, x, y);
}
static void save(const char *name, int group) {
    for (int i = 0; i < count; i++) { Shot s = shots[i];
        CGColorSpaceRef c = CGColorSpaceCreateWithName(kCGColorSpaceSRGB); CGContextRef g = CGBitmapContextCreate(s.pixels, s.w, s.h, 8, s.row, c, kCGImageAlphaNoneSkipFirst | kCGBitmapByteOrder32Little); CGImageRef m = CGBitmapContextCreateImage(g);
        NSURL *to = [NSURL fileURLWithPath:[NSString stringWithFormat:@"out/%s-%d-%04.0f.png", name, group, s.at - begun]]; CGImageDestinationRef d = CGImageDestinationCreateWithURL((__bridge CFURLRef)to, CFSTR("public.png"), 1, NULL);
        CGImageDestinationAddImage(d, m, NULL); CGImageDestinationFinalize(d); CFRelease(d); CGImageRelease(m); CGContextRelease(g); CGColorSpaceRelease(c); }
}
static int order(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int argc, char **argv) { @autoreleasepool {
    if (argc < 8) { fprintf(stderr, "film9 X Y W H MS NAME STEP...\n"); return 1; }
    double X = atof(argv[1]), Y = atof(argv[2]), W = atof(argv[3]), H = atof(argv[4]), after = atof(argv[5]); const char *name = argv[6]; int times = getenv("TIMES") ? atoi(getenv("TIMES")) : 1; bool wants = !getenv("KEEP") || atoi(getenv("KEEP")); if (getenv("MOST")) most = MIN(atoi(getenv("MOST")), 600);
    lock = [NSLock new]; Eye *eye = [Eye new]; __block SCStream *stream; [NSApplication sharedApplication]; double scale = NSScreen.screens.firstObject.backingScaleFactor;
    [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *all, NSError *e) {
        if (!all) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); }
        SCDisplay *d = all.displays.firstObject; for (SCDisplay *x in all.displays) if (x.displayID == CGMainDisplayID()) d = x;
        SCStreamConfiguration *c = [SCStreamConfiguration new]; c.sourceRect = CGRectMake(X, Y, W, H); c.width = W * scale; c.height = H * scale; c.pixelFormat = 'BGRA'; c.showsCursor = getenv("CURSOR") != NULL; c.minimumFrameInterval = kCMTimeZero; c.queueDepth = 8; c.colorSpaceName = kCGColorSpaceSRGB;
        stream = [[SCStream alloc] initWithFilter:[[SCContentFilter alloc] initWithDisplay:d excludingWindows:@[]] configuration:c delegate:eye];
        [stream addStreamOutput:eye type:SCStreamOutputTypeScreen sampleHandlerQueue:dispatch_queue_create("eye", NULL) error:nil]; [stream startCaptureWithCompletionHandler:^(NSError *e) { if (e) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); } }];
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1200 * NSEC_PER_MSEC), dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
        static double first[40][100], last[40][100]; static int pictures[40][100], got[40], none[40]; int groups = 0;
        for (int round = 0; round < times; round++) { int group = 0, k = 7;
            while (k < argc && group < 40) {
                keeps = wants && round == 0; bool marked = false;
                for (; k < argc && strcmp(argv[k], "/"); k++) { const char *s = argv[k];
                    if (!marked && strcmp(s, "wait") && strcmp(s, "mark")) { mark(); marked = true; }
                    if (!strcmp(s, "key")) { key(atoi(argv[k + 1]), argv[k + 2]); k += 2; }
                    else if (!strcmp(s, "click")) { double x = atof(argv[k + 1]), y = atof(argv[k + 2]); mouse(kCGEventMouseMoved, x, y); usleep(20000); mark(); mouse(kCGEventLeftMouseDown, x, y); usleep(15000); mouse(kCGEventLeftMouseUp, x, y); k += 2; }
                    else if (!strcmp(s, "down")) { mouse(kCGEventMouseMoved, atof(argv[k + 1]), atof(argv[k + 2])); usleep(40000); mouse(kCGEventLeftMouseDown, mx, my); is_down = true; k += 2; }
                    else if (!strcmp(s, "up")) { mouse(kCGEventLeftMouseUp, mx, my); is_down = false; }
                    else if (!strcmp(s, "move")) { mouse(is_down ? kCGEventLeftMouseDragged : kCGEventMouseMoved, atof(argv[k + 1]), atof(argv[k + 2])); k += 2; }
                    else if (!strcmp(s, "glide")) { glide(atof(argv[k + 1]), atof(argv[k + 2]), atof(argv[k + 3])); k += 3; }
                    else if (!strcmp(s, "wait")) { usleep(atof(argv[++k]) * 1000); }
                    else if (!strcmp(s, "mark")) { mark(); marked = true; }
                    else if (!strcmp(s, "run")) { char *all[] = {"sh", "-c", argv[++k], NULL}; pid_t p; mark(); marked = true; posix_spawn(&p, "/bin/sh", NULL, NULL, all, environ); }
                    else { fprintf(stderr, "What is %s?\n", s); exit(1); } }
                usleep(after * 1000); [lock lock]; double end = begun; int n = seen_n; if (n && round < 100) { first[group][got[group]] = seen[0] - end; last[group][got[group]] = seen[n - 1] - end; pictures[group][got[group]++] = n; } else none[group]++; bool was = keeps; keeps = false; [lock unlock];
                if (round == 0) { printf("  %s-%d, a picture after", name, group); for (int i = 0; i < n && i < 40; i++) printf(" %.0f", seen[i] - end); printf(" ms\n"); }
                if (was) save(name, group);
                [lock lock]; begun = 0; [lock unlock]; group++; k++; if (group > groups) groups = group;
                usleep(120000 + arc4random_uniform(120000)); } }
        if (times > 1) for (int g = 0; g < groups; g++) { int n = got[g]; if (!n) { printf("  %s-%d: nothing seen\n", name, g); continue; } double p[100]; for (int i = 0; i < n; i++) p[i] = pictures[g][i]; qsort(first[g], n, 8, order); qsort(last[g], n, 8, order); qsort(p, n, 8, order);
            printf("  %s-%d: the first picture after %.0f ms in the middle (%.0f to %.0f), the last after %.0f (%.0f to %.0f), %.0f pictures, %d times%s\n", name, g, first[g][n / 2], first[g][0], first[g][n - 1], last[g][n / 2], last[g][0], last[g][n - 1], p[n / 2], n, none[g] ? [NSString stringWithFormat:@", %d times nothing", none[g]].UTF8String : ""); }
        exit(0);
    });
    [NSApplication.sharedApplication setActivationPolicy:NSApplicationActivationPolicyProhibited]; [NSApp run];
} return 0; }
