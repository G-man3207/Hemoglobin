#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
extern int sandbox_init(const char *profile, uint64_t flags, char **error);
static int beats; static const char *how; static NSWindow *w; static CADisplayLink *link_; static BOOL has(char c) { return strchr(how, c) != NULL; }
static void nothing(id me, SEL name, id x) {}
static BOOL yes(id me, SEL name) { return YES; }
static id none(id me, SEL name) { return @[]; }
@interface V : NSView @end
@implementation V
- (void)beat:(CADisplayLink *)l { beats++; }
@end
static void front(void) { [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; }
static void make(void) {
    Class c = objc_allocateClassPair(V.class, "HemoLike", 0);
    if (has('D')) for (NSString *n in @[@"windowDidResize:", @"windowDidMove:", @"windowDidBecomeKey:", @"windowDidResignKey:", @"windowDidChangeOcclusionState:", @"windowDidChangeScreen:", @"windowDidChangeBackingProperties:"]) class_addMethod(c, NSSelectorFromString(n), (IMP)nothing, "v@:@");
    if (has('V')) class_addMethod(c, @selector(viewDidChangeEffectiveAppearance), (IMP)nothing, "v@:");
    if (has('O')) for (NSString *n in @[@"isOpaque", @"acceptsFirstResponder"]) class_addMethod(c, NSSelectorFromString(n), (IMP)yes, "B@:");
    if (has('C')) class_addMethod(c, @selector(accessibilityChildren), (IMP)none, "@@:");
    if (has('E')) for (NSString *n in @[@"mouseDown:", @"mouseUp:", @"mouseMoved:", @"scrollWheel:", @"keyDown:", @"keyUp:", @"flagsChanged:"]) class_addMethod(c, NSSelectorFromString(n), (IMP)nothing, "v@:@");
    objc_registerClassPair(c);
    NSRect r = NSMakeRect(0, 0, 973, 600); w = [[NSWindow alloc] initWithContentRect:r styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | (has('N') ? NSWindowStyleMaskFullSizeContentView : 0) backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO;
    if (has('N')) { w.titlebarAppearsTransparent = YES; w.titleVisibility = NSWindowTitleHidden; w.toolbar = [[NSToolbar alloc] initWithIdentifier:@"x"]; w.toolbarStyle = NSWindowToolbarStyleUnifiedCompact; }
    if (has('T')) w.tabbingMode = NSWindowTabbingModeDisallowed; if (has('S')) w.colorSpace = NSColorSpace.sRGBColorSpace;
    V *v = [[c alloc] initWithFrame:r]; if (has('H')) v.layer = [CALayer new]; v.wantsLayer = YES; CALayer *p = [CALayer new]; p.frame = r; p.backgroundColor = NSColor.orangeColor.CGColor; [v.layer addSublayer:p]; if (has('R')) v.layerContentsRedrawPolicy = NSViewLayerContentsRedrawNever;
    w.contentView = v; if (has('D')) w.delegate = (id)v;
    void (^begin)(void) = ^{ link_ = [v displayLinkWithTarget:v selector:@selector(beat:)]; if (has('P')) link_.paused = YES; [link_ addToRunLoop:NSRunLoop.mainRunLoop forMode:has('W') ? [NSString stringWithUTF8String:"kCFRunLoopCommonModes"] : has('B') ? [NSString stringWithUTF8String:"kCFRunLoopDefaultMode"] : NSRunLoopCommonModes]; if (has('P')) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1500 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ link_.paused = NO; }); };
    if (has('L') || !has('K')) begin(); if (has('K')) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ front(); if (!has('L')) begin(); }); else front();
}
static void lock(NSString *out) {
    NSMutableString *r = [NSMutableString stringWithString:@"(version 1)(allow default)"]; NSString *home = NSHomeDirectory();
    for (NSArray *x in @[@[@"net", @"(deny network*)"], @[@"exec", @"(deny process-exec* process-fork)"], @[@"info", @"(deny process-info*)"], @[@"job", @"(deny job-creation)"], @[@"event", @"(deny appleevent-send)"], @[@"open", @"(deny lsopen)"], @[@"write", @"(deny file-write*)"], @[@"pref", @"(deny user-preference-write)"], @[@"dev", @"(deny device-camera device-microphone)"], @[@"signal", @"(deny signal)"],
        @[@"mach", @"(deny mach-lookup (global-name \"com.apple.metadata.mds\") (global-name \"com.apple.xpc.smd\"))"], @[@"sysctl", @"(deny sysctl-read (sysctl-name-prefix \"kern.procargs\"))"]]) if (![x[0] isEqual:out]) [r appendString:x[1]];
    [r appendString:@"(allow signal process-info* (target self))(allow file-write* (literal \"/dev/null\") (literal \"/dev/dtracehelper\"))"];
    if (![out isEqual:@"read"]) [r appendFormat:@"(deny file-read-data (subpath \"%@\") (subpath \"/Volumes\") (subpath \"/private/tmp\") (regex #\"^/private/var/folders/[^/]+/[^/]+/T/\"))(allow file-read-data (subpath \"%@/Library/Keychains\"))", home, home];
    if (![out isEqual:@"write"]) [r appendString:@"(allow file-read-data file-write* (regex #\"^/private/var/folders/[^/]+/[^/]+/C/(mds|com.apple.metal|io.hemoglobin.hemo)(/|$)\"))"];
    char *why = NULL; if (sandbox_init(r.UTF8String, 0, &why)) printf("  the lock doesn't close: %s\n", why);
}
int main(int argc, char **argv) { @autoreleasepool {
    how = argv[1]; if (has('Z')) lock(argc > 2 ? @(argv[2]) : @""); NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    if (has('M')) dispatch_async(dispatch_get_main_queue(), ^{ make(); }); else make();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ beats = 0; dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ printf("  %-20s %-7s %d beats in 3 s, time stamp %.1f, paused %d, visible %d\n", how, argc > 2 ? argv[2] : "", beats, link_.timestamp, link_.paused, (w.occlusionState & NSWindowOcclusionStateVisible) != 0); fflush(stdout); exit(0); }); });
    [app run];
} return 0; }
