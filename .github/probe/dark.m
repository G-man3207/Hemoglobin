#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
static double from; static NSWindow *w; static int beats;
static double ms(void) { return (CFAbsoluteTimeGetCurrent() - from) * 1000; }
static void say(NSString *what) { printf("    %7.0f ms  %-44s seen: %d, on screens: %lu, %g x %g, its screen: %s, beats so far %d\n", ms(), what.UTF8String, (w.occlusionState & NSWindowOcclusionStateVisible) != 0, NSScreen.screens.count, w.frame.size.width, w.frame.size.height, w.screen.localizedName.UTF8String ?: "none", beats); fflush(stdout); }
@interface D : NSObject @end
@implementation D
- (void)heard:(NSNotification *)n { say(n.name); }
- (void)beat:(CADisplayLink *)l { beats++; }
@end
int main(int c, char **v) { @autoreleasepool {
  [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; D *d = [D new];
  w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 500, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
  for (NSString *n in @[NSWindowDidChangeOcclusionStateNotification, NSWindowDidChangeScreenNotification, NSWindowDidChangeBackingPropertiesNotification, NSWindowDidResignKeyNotification, NSWindowDidBecomeKeyNotification, NSWindowDidMoveNotification]) [NSNotificationCenter.defaultCenter addObserver:d selector:@selector(heard:) name:n object:w];
  for (NSString *n in @[NSApplicationDidChangeScreenParametersNotification, NSApplicationDidChangeOcclusionStateNotification, NSApplicationDidResignActiveNotification, NSApplicationDidBecomeActiveNotification]) [NSNotificationCenter.defaultCenter addObserver:d selector:@selector(heard:) name:n object:nil];
  for (NSString *n in @[NSWorkspaceScreensDidSleepNotification, NSWorkspaceScreensDidWakeNotification, NSWorkspaceSessionDidResignActiveNotification, NSWorkspaceSessionDidBecomeActiveNotification, NSWorkspaceWillSleepNotification, NSWorkspaceDidWakeNotification]) [NSWorkspace.sharedWorkspace.notificationCenter addObserver:d selector:@selector(heard:) name:n object:nil];
  CADisplayLink *link = [w.contentView displayLinkWithTarget:d selector:@selector(beat:)]; [link addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
  from = CFAbsoluteTimeGetCurrent();
  [NSThread detachNewThreadWithBlock:^{
    for (int round = 0; round < 2; round++) {
      sleep(3); dispatch_sync(dispatch_get_main_queue(), ^{ from = CFAbsoluteTimeGetCurrent(); say(@"-- the screen goes dark"); }); system("pmset displaysleepnow"); sleep(atoi(v[1]));
      dispatch_sync(dispatch_get_main_queue(), ^{ from = CFAbsoluteTimeGetCurrent(); say(@"-- and on again"); }); system("caffeinate -u -t 1"); sleep(3);
    }
    exit(0);
  }];
  [NSApp run];
} }
