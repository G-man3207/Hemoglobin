#import <Cocoa/Cocoa.h>
static NSMutableArray<NSWindow *> *all; static double from;
static void say(NSString *s) { FILE *f = fopen("/tmp/restore10.said", "a"); fprintf(f, "      %5.0f ms  %s\n", (CFAbsoluteTimeGetCurrent() - from) * 1000, s.UTF8String); fclose(f); }
@interface Brings : NSObject <NSApplicationDelegate, NSWindowRestoration>
@end
static NSWindow *make(NSString *name, double x) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(x, 200, 500, 300) styleMask:15 backing:NSBackingStoreBuffered defer:NO];
    w.releasedWhenClosed = NO; w.title = w.identifier = name; w.restorable = YES; w.restorationClass = Brings.class; w.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary; [all addObject:w]; return w; }
@implementation Brings
+ (void)restoreWindowWithIdentifier:(NSUserInterfaceItemIdentifier)name state:(NSCoder *)state completionHandler:(void (^)(NSWindow *, NSError *))done { say([@"AppKit asks for " stringByAppendingString:name]); done(make(name, 150), nil); }
- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)a { return YES; }
- (void)applicationDidFinishLaunching:(NSNotification *)n { say(@"launched"); }
- (void)applicationWillFinishLaunching:(NSNotification *)n { say(@"will launch"); }
@end
int main(int c, char **v) { @autoreleasepool {
    from = CFAbsoluteTimeGetCurrent(); all = [NSMutableArray array]; [NSApplication sharedApplication]; static Brings *b; b = [Brings new]; NSApp.delegate = b; double seconds = 6; BOOL two = NO;
    NSArray *a = NSProcessInfo.processInfo.arguments; for (NSString *x in a) { if ([x isEqual:@"two"]) two = YES; else if (x.doubleValue > 0) seconds = x.doubleValue; }
    if (two) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC / 2), dispatch_get_main_queue(), ^{ [make(@"one", 100) makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [make(@"two", 300) makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; }); }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(seconds * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ [NSApp terminate:nil]; });
    [NSApp run];
} return 0; }
