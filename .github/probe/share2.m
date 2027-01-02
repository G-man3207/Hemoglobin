#import <Cocoa/Cocoa.h>
#import <ScreenCaptureKit/ScreenCaptureKit.h>
@interface Hears : NSObject <SCContentSharingPickerObserver, SCStreamOutput, SCStreamDelegate>
@property (retain) SCStream *stream; @property int count; @property BOOL other; @property double keep; @property (retain) NSString *last;
@end
static double now(void) { return NSProcessInfo.processInfo.systemUptime; }
static double begun; static int back;
#define say(...) do { printf("  %5.2f ", now() - begun); printf(__VA_ARGS__); printf("\n"); fflush(stdout); } while (0)
@implementation Hears
- (void)contentSharingPicker:(SCContentSharingPicker *)p didCancelForStream:(SCStream *)s { say("cancelled"); exit(0); }
- (void)contentSharingPickerStartDidFailWithError:(NSError *)e { say("the picker failed: %s", e.description.UTF8String); exit(1); }
- (void)contentSharingPicker:(SCContentSharingPicker *)p didUpdateWithFilter:(SCContentFilter *)f forStream:(SCStream *)s {
    say("chosen: style %ld, %g,%g %gx%g, %g pixels a point, main thread %d, stream %s", (long)f.style, f.contentRect.origin.x, f.contentRect.origin.y, f.contentRect.size.width, f.contentRect.size.height, f.pointPixelScale, NSThread.isMainThread, s ? "yes" : "no");
    if (self.other) { say("and that would be another one"); return; }
    if (self.stream) { [self.stream updateContentFilter:f completionHandler:^(NSError *e) { say("changed: %s", e.description.UTF8String ?: "fine"); }]; return; }
    SCStreamConfiguration *c = [SCStreamConfiguration new];
    c.width = f.contentRect.size.width * f.pointPixelScale; c.height = f.contentRect.size.height * f.pointPixelScale; c.pixelFormat = '420v'; c.showsCursor = YES; c.minimumFrameInterval = CMTimeMake(1, 30); c.scalesToFit = YES; c.colorMatrix = kCGDisplayStreamYCbCrMatrix_ITU_R_601_4;
    self.stream = [[SCStream alloc] initWithFilter:f configuration:c delegate:self]; NSError *e = nil;
    [self.stream addStreamOutput:self type:SCStreamOutputTypeScreen sampleHandlerQueue:dispatch_get_main_queue() error:&e]; if (e) say("output: %s", e.description.UTF8String);
    if (back) { [p removeObserver:self]; p.active = NO; say("steps back from the picker"); }
    [self.stream startCaptureWithCompletionHandler:^(NSError *e) { say("begins: %s", e.description.UTF8String ?: "fine"); }];
}
- (void)stream:(SCStream *)s didStopWithError:(NSError *)e { say("ended: %s", e.description.UTF8String); exit(2); }
- (void)stream:(SCStream *)s didOutputSampleBuffer:(CMSampleBufferRef)b ofType:(SCStreamOutputType)t {
    CVImageBufferRef i = CMSampleBufferGetImageBuffer(b); NSDictionary *a = ((__bridge NSArray *)CMSampleBufferGetSampleAttachmentsArray(b, false)).firstObject;
    self.count++; static int full, empty, none, idle; static double told; long status = [a[SCStreamFrameInfoStatus] longValue]; NSArray *dirty = a[SCStreamFrameInfoDirtyRects];
    if (status != 0) idle++; else if (!dirty) none++; else if (dirty.count == 0) empty++; else full++;
    if (now() > told + 2) { told = now(); say("so far %d new with a part that changed, %d without any, %d that do not say, %d idle; the last: %s", full, empty, none, idle, [[dirty.description componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet] componentsJoinedByString:@""].UTF8String); }
    if (!i) return;
    NSString *is = [NSString stringWithFormat:@"%zux%zu, content %@, content scale %@, scale %@, bounding %@", CVPixelBufferGetWidth(i), CVPixelBufferGetHeight(i), a[SCStreamFrameInfoContentRect], a[SCStreamFrameInfoContentScale], a[SCStreamFrameInfoScaleFactor], a[SCStreamFrameInfoBoundingRect]];
    is = [[is componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet] componentsJoinedByString:@""];
    if ([is isEqual:self.last]) { if (self.keep && now() > self.keep) { self.keep = 0; [self save:i]; } return; }
    self.last = is; self.keep = now() + 0.8; say("picture %d: %s", self.count, is.UTF8String);
}
- (void)save:(CVImageBufferRef)i {
    static int k = 0; CIImage *c = [CIImage imageWithCVPixelBuffer:i]; NSBitmapImageRep *r = [[NSBitmapImageRep alloc] initWithCIImage:c];
    NSString *name = [NSString stringWithFormat:@"out/shared-%02d.png", ++k]; [[r representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:name atomically:YES]; say("kept as %s", name.UTF8String);
}
@end
int main(int argc, char **argv) { @autoreleasepool {
    begun = now(); back = argc > 5 ? atoi(argv[5]) : 0; freopen([NSString stringWithFormat:@"/tmp/share-%s.txt", argv[1]].UTF8String, "a", stdout); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];
    say("bundle %s, may see the screen: %d", NSBundle.mainBundle.bundleIdentifier.UTF8String ?: "none", CGPreflightScreenCaptureAccess());
    Hears *h = [Hears new]; SCContentSharingPicker *p = SCContentSharingPicker.sharedPicker;
    SCContentSharingPickerConfiguration *c = [SCContentSharingPickerConfiguration new]; c.allowedPickerModes = SCContentSharingPickerModeSingleWindow | SCContentSharingPickerModeSingleDisplay; p.defaultConfiguration = c; if (atoi(argv[3])) p.maximumStreamCount = @(atoi(argv[3])); say("allowed: %s", p.maximumStreamCount.description.UTF8String ?: "nothing said");
    [p addObserver:h]; p.active = YES; [p present]; say("asked");
    if (atoi(argv[4])) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, atoi(argv[4]) * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ say("asks once more here"); h.other = YES; [p present]; });
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, atoi(argv[2]) * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ say("%d pictures in all", h.count); if (h.stream) [h.stream stopCaptureWithCompletionHandler:^(NSError *e) { say("stopped"); exit(0); }]; else exit(3); });
    [NSApp run];
} return 0; }
