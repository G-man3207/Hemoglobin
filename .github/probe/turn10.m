#import <Cocoa/Cocoa.h>
static double from; static NSWindow *w[2];
static void say(NSString *what) { printf("    %5.0f ms  %s\n", (CACurrentMediaTime() - from) * 1000, what.UTF8String); fflush(stdout); }
@interface Hears : NSObject <NSWindowDelegate>
@end
@implementation Hears
- (void)on:(NSNotification *)n { say([NSString stringWithFormat:@"%@: %@%@", [n.object title], [n.name stringByReplacingOccurrencesOfString:@"NSWindow" withString:@""], [n.object styleMask] & NSWindowStyleMaskFullScreen ? @" (full)" : @""]); }
- (void)windowWillEnterFullScreen:(NSNotification *)n { [self on:n]; }
- (void)windowDidEnterFullScreen:(NSNotification *)n { [self on:n]; }
- (void)windowDidFailToEnterFullScreen:(NSWindow *)x { say([NSString stringWithFormat:@"%@: REFUSED", x.title]); }
@end
static void after(double s, void (^f)(void)) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(s * 1e9)), dispatch_get_main_queue(), f); }
static void turn(int i) { say([NSString stringWithFormat:@"%@: asked", w[i].title]); [w[i] toggleFullScreen:nil]; say([NSString stringWithFormat:@"%@: asked, and back", w[i].title]); }
int main(int c, char **v) { @autoreleasepool {
    double gap = atof(v[1]); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; Hears *h = [Hears new]; from = CACurrentMediaTime();
    for (int i = 0; i < 2; i++) { w[i] = [[NSWindow alloc] initWithContentRect:NSMakeRect(100 + 200 * i, 200, 500, 300) styleMask:15 backing:NSBackingStoreBuffered defer:NO]; w[i].releasedWhenClosed = NO; w[i].title = i ? @"two" : @"one"; w[i].collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary; w[i].delegate = h; }
    [NSApp activateIgnoringOtherApps:YES];
    after(1, ^{ from = CACurrentMediaTime(); [w[0] makeKeyAndOrderFront:nil]; turn(0); if (gap == 0) { [w[1] makeKeyAndOrderFront:nil]; turn(1); } });
    if (gap > 0) { after(1.05, ^{ [w[1] makeKeyAndOrderFront:nil]; }); after(1 + gap, ^{ turn(1); }); }
    after(8, ^{ for (int i = 0; i < 2; i++) say([NSString stringWithFormat:@"at the end %@ is %@", w[i].title, w[i].styleMask & NSWindowStyleMaskFullScreen ? @"full" : @"NOT full"]); exit(0); });
    [NSApp run];
} return 0; }
