#import <Cocoa/Cocoa.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
static FILE *out, *turns; static int X, Y, H, size, count, fine = 1; static double gone;
static double now(void) { return NSProcessInfo.processInfo.systemUptime * 1000; }
@interface Rows : NSObject <SCStreamOutput, SCStreamDelegate> @end
@implementation Rows
- (void)stream:(SCStream *)s didStopWithError:(NSError *)e { fprintf(stderr, "ended: %s\n", e.description.UTF8String); }
- (void)stream:(SCStream *)s didOutputSampleBuffer:(CMSampleBufferRef)b ofType:(SCStreamOutputType)t {
    CVImageBufferRef i = CMSampleBufferGetImageBuffer(b); if (!i) return;
    double at = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(b)) * 1000; CVPixelBufferLockBaseAddress(i, kCVPixelBufferLock_ReadOnly);
    const uint8_t *p = CVPixelBufferGetBaseAddress(i); size_t row = CVPixelBufferGetBytesPerRow(i); uint32_t all[H];
    for (int y = 0; y < H; y++) { uint32_t v = 0; int sure = 1; for (int k = 0; k < 24; k++) { int g = p[(Y + y) * fine * row + (X + k * size + size / 2) * fine * 4 + 1]; if (g > 80 && g < 176) sure = 0; v = v << 1 | (g > 127); } all[y] = sure ? v : 0x2000000; }
    CVPixelBufferUnlockBaseAddress(i, kCVPixelBufferLock_ReadOnly); fwrite(&at, 8, 1, out); fwrite(all, 4, H, out); count++;
}
@end
static void turn(double dy, int phase, int coasts, BOOL lines) {
    CGEventRef e = CGEventCreateScrollWheelEvent2(NULL, lines ? kCGScrollEventUnitLine : kCGScrollEventUnitPixel, 1, (int)-dy, 0, 0);
    if (!lines) { CGEventSetIntegerValueField(e, kCGScrollWheelEventIsContinuous, 1); CGEventSetIntegerValueField(e, kCGScrollWheelEventScrollPhase, phase); CGEventSetIntegerValueField(e, kCGScrollWheelEventMomentumPhase, coasts); }
    double at = now(); CGEventPost(kCGHIDEventTap, e); CFRelease(e); gone += (int)dy; fwrite(&at, 8, 1, turns); fwrite(&gone, 8, 1, turns);
}
int main(int argc, char **argv) { @autoreleasepool {
    if (getenv("FINE")) fine = atoi(getenv("FINE"));
    out = fopen(argv[1], "wb"); X = atoi(argv[2]); Y = atoi(argv[3]); H = atoi(argv[4]); size = atoi(argv[5]); double seconds = atof(argv[6]), step = atof(argv[8]), every = atof(argv[9]); BOOL wheel = !strcmp(argv[7], "wheel"), steady = !strcmp(argv[7], "steady"); turns = fopen([[NSString stringWithFormat:@"%s.turns", argv[1]] UTF8String], "wb"); [NSApplication sharedApplication];
    CGWarpMouseCursorPosition(CGPointMake(X + 400, Y + H / 2)); CGEventRef m = CGEventCreateMouseEvent(NULL, kCGEventMouseMoved, CGPointMake(X + 400, Y + H / 2), 0); CGEventPost(kCGHIDEventTap, m); CFRelease(m);
    Rows *r = [Rows new]; __block SCStream *stream;
    [SCShareableContent getShareableContentWithCompletionHandler:^(SCShareableContent *all, NSError *e) {
        if (!all) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); }
        SCDisplay *d = all.displays.firstObject; for (SCDisplay *x in all.displays) if (x.displayID == CGMainDisplayID()) d = x; SCStreamConfiguration *c = [SCStreamConfiguration new]; c.width = d.width * fine; c.height = d.height * fine; c.pixelFormat = 'BGRA'; c.showsCursor = NO; c.minimumFrameInterval = kCMTimeZero; c.queueDepth = 8;
        stream = [[SCStream alloc] initWithFilter:[[SCContentFilter alloc] initWithDisplay:d excludingWindows:@[]] configuration:c delegate:r];
        [stream addStreamOutput:r type:SCStreamOutputTypeScreen sampleHandlerQueue:dispatch_queue_create("rows", NULL) error:nil]; [stream startCaptureWithCompletionHandler:^(NSError *e) { if (e) { fprintf(stderr, "%s\n", e.description.UTF8String); exit(1); } }];
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_global_queue(QOS_CLASS_USER_INTERACTIVE, 0), ^{
        double end = now() + seconds * 1000, next = now(); int n = 0;
        while (now() < end) {
            if (wheel) turn(step, 0, 0, YES);
            else if (steady) turn(step, n ? 2 : 1, 0, NO);
            else { double t = n * every; int k = (int)(t / 1200); double in = t - k * 1200.0; int f = in < every, u = in < 500; if (u) turn(step, f ? 1 : 2, 0, NO); else if (in - every < 500) { turn(0, 4, 0, NO); turn(step, 0, 1, NO); } else if (in + every >= 1200) turn(0, 0, 3, NO); else turn(step * pow(0.2, (in - 500) / 700), 0, 2, NO); }
            n++; next += every; double left = next - now(); if (left > 0) usleep(left * 1000);
        }
        if (steady) turn(0, 4, 0, NO);
        usleep(1500000); fclose(turns); [stream stopCaptureWithCompletionHandler:^(NSError *e) { fclose(out); fprintf(stderr, "%d pictures\n", count); exit(0); }];
    });
    [NSApp run];
} return 0; }
