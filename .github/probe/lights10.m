#import <Cocoa/Cocoa.h>
static NSWindow *win; static NSString *mode; static NSDate *start; static bool is_full;
static double top(void) { return NSScreen.screens.firstObject.frame.size.height; }
static const char *R(NSRect r) { return [NSString stringWithFormat:@"%.1f,%.1f %.1fx%.1f", r.origin.x, top() - NSMaxY(r), r.size.width, r.size.height].UTF8String; }
static NSRect there(NSView *v) { return [v.window convertRectToScreen:[v convertRect:v.bounds toView:nil]]; }
static void tree(NSView *v, int d) {
    printf("      %*s%s %s%s%s alpha %.2f\n", d * 2, "", object_getClassName(v), R(there(v)), v.isHidden ? " HIDDEN" : "", v.isOpaque ? " opaque" : "", v.alphaValue);
    if (d < 8) for (NSView *x in v.subviews) tree(x, d + 1);
}
static NSView *light(int k) { return [win standardWindowButton:k]; }
static bool wants(NSString *m) { return [mode isEqualToString:m]; }
static bool bares(void) { return wants(@"only") || wants(@"tall") || wants(@"mask"); }
static bool is_out(void) { return light(0).alphaValue > 0; }
static void say(const char *what) { printf("  %5.0f ms %s", -start.timeIntervalSinceNow * 1000, what); }
@interface Page : NSView { @public double covered; } @end
@implementation Page
- (BOOL)isFlipped { return YES; }
- (void)drawRect:(NSRect)r {
    [[NSColor colorWithSRGBRed:0.90 green:0.88 blue:0.86 alpha:1] setFill]; NSRectFill(self.bounds);
    double left = is_out() && bares() ? 78 : 8, y = covered;
    [NSColor.grayColor setFill]; for (int i = 0; i < 5; i++) [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(left + i * 34, y + 5, 28, 28) xRadius:6 yRadius:6] fill];
    [NSColor.whiteColor setFill]; [[NSBezierPath bezierPathWithRoundedRect:NSMakeRect(8, y + 38, self.bounds.size.width - 16, 900) xRadius:8 yRadius:8] fill];
    [[NSString stringWithFormat:@"%@, covered by %.1f", mode, covered] drawAtPoint:NSMakePoint(400, y + 200) withAttributes:@{NSFontAttributeName: [NSFont systemFontOfSize:30]}];
}
- (void)mouseDown:(NSEvent *)e { NSPoint p = [self convertPoint:e.locationInWindow fromView:nil]; say("our view: "); printf("pressed at %.0f,%.0f\n", p.x, p.y); }
@end
static Page *page;
/// Hides all around the buttons.
static bool strip(NSView *v) {
    for (int k = 0; k < 3; k++) if (v == light(k)) return true;
    bool has = false; NSMutableArray *others = [NSMutableArray new];
    for (NSView *x in v.subviews) if (strip(x)) has = true; else [others addObject:x];
    if (has) for (NSView *x in others) x.hidden = YES;
    return has;
}
static void look(const char *when) {
    NSWindow *bar = light(0).window; say(when); printf(" the bar is %s %s, opaque %d, shadow %d, alpha %.2f, ignores the mouse %d, level %ld; ours is at %s\n", object_getClassName(bar), R(bar.frame), bar.isOpaque, bar.hasShadow, bar.alphaValue, bar.ignoresMouseEvents, (long)bar.level, R(win.frame));
    NSView *root = bar.contentView; while (root.superview) root = root.superview; tree(root, 0);
    printf("LIGHTS"); for (int k = 0; k < 3; k++) { NSRect r = there(light(k)); printf(" %.0f %.0f", NSMidX(r), top() - NSMidY(r)); } printf("\n");
}
@interface Owner : NSObject <NSWindowDelegate> @end
@implementation Owner
- (void)windowWillEnterFullScreen:(NSNotification *)n { if (!wants(@"tall") && !wants(@"mask")) win.toolbar.visible = NO; }
- (void)windowDidEnterFullScreen:(NSNotification *)n {
    is_full = true; NSWindow *bar = light(0).window; look("fills the screen:");
    if (bar == win) { printf("  no window for the bar\n"); return; }
    if (wants(@"today")) { bar.contentView.hidden = YES; bar.ignoresMouseEvents = YES; }
    NSView *c = bar.contentView; CALayer *l = c.layer; printf("  its view: layer %s, contents %s, shadow %.2f, %lu sublayers, wantsUpdateLayer %d, policy %ld, clips %d\n", object_getClassName(l), [NSString stringWithFormat:@"%@", l.contents].UTF8String, l.shadowOpacity, (unsigned long)l.sublayers.count, c.wantsUpdateLayer, (long)c.layerContentsRedrawPolicy, c.clipsToBounds); for (CALayer *x in l.sublayers) printf("    %s %s contents %s shadow %.2f\n", object_getClassName(x), R(x.frame), [NSString stringWithFormat:@"%@", x.contents].UTF8String, x.shadowOpacity);
    if (wants(@"mask")) { CALayer *m = [CALayer new]; m.backgroundColor = NSColor.blackColor.CGColor; NSRect r = [c convertRect:NSUnionRect(light(0).bounds, light(0).bounds) fromView:light(0)]; r = NSMakeRect(0, NSMinY(r) - 6, 84, r.size.height + 12); m.frame = r; l.mask = m; printf("  a mask at %.0f,%.0f %.0fx%.0f of %.0fx%.0f, flipped %d\n", r.origin.x, r.origin.y, r.size.width, r.size.height, c.bounds.size.width, c.bounds.size.height, c.isFlipped); }
    if (bares()) { NSView *root = bar.contentView; while (root.superview) root = root.superview; strip(root); bar.ignoresMouseEvents = YES; look("after that:"); }
}
- (void)windowWillExitFullScreen:(NSNotification *)n { say("on the way back\n"); is_full = false; page->covered = 0; page.needsDisplay = YES; }
- (void)windowDidExitFullScreen:(NSNotification *)n { win.toolbar.visible = YES; look("a window again:"); }
@end
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); mode = @(argv[1]); start = NSDate.date; NSApplication *app = NSApplication.sharedApplication; app.activationPolicy = NSApplicationActivationPolicyRegular;
    NSMenu *all = [NSMenu new], *first = [NSMenu new], *view = [[NSMenu alloc] initWithTitle:@"View"]; NSMenuItem *a = [NSMenuItem new], *b = [NSMenuItem new]; [all addItem:a]; [all addItem:b]; a.submenu = first; b.submenu = view; [first addItemWithTitle:@"Quit" action:@selector(terminate:) keyEquivalent:@"q"]; [view addItemWithTitle:@"Full" action:@selector(toggleFullScreen:) keyEquivalent:@""]; app.mainMenu = all;
    win = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 1100, 700) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable | NSWindowStyleMaskFullSizeContentView backing:NSBackingStoreBuffered defer:NO];
    win.releasedWhenClosed = NO; win.title = @"Lights"; win.titleVisibility = NSWindowTitleHidden; win.titlebarAppearsTransparent = YES; win.titlebarSeparatorStyle = NSTitlebarSeparatorStyleNone; win.toolbar = [[NSToolbar alloc] initWithIdentifier:@"x"]; win.toolbarStyle = NSWindowToolbarStyleUnifiedCompact; win.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary;
    page = [[Page alloc] initWithFrame:NSMakeRect(0, 0, 1100, 700)]; win.contentView = page; static Owner *owner; owner = [Owner new]; win.delegate = owner; [win makeKeyAndOrderFront:nil]; [app activateIgnoringOtherApps:YES];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1200 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ look("in a window:"); [win toggleFullScreen:nil]; });
    static double was = -1, shone = -1; static bool lets = false;
    [NSRunLoop.mainRunLoop addTimer:[NSTimer timerWithTimeInterval:1 / 120.0 repeats:YES block:^(NSTimer *t) {
        NSWindow *bar = light(0).window; if (!is_full || bar == win || !bar) return;
        double covered = MAX(0, NSMaxY(win.frame) - NSMaxY(bar.frame)); NSRect r = NSInsetRect(NSUnionRect(there(light(0)), there(light(2))), -4, -4); bool over = is_out() && NSPointInRect(NSEvent.mouseLocation, r);
        if (wants(@"keep")) covered = 0;
        if (covered != was) { was = covered; say("covered by "); printf("%.1f, the bar is at %s, the close button at %s\n", MAX(0, NSMaxY(win.frame) - NSMaxY(bar.frame)), R(bar.frame), R(there(light(0)))); page->covered = covered; page.needsDisplay = YES; }
        if (light(0).alphaValue != shone) { shone = light(0).alphaValue; say("the buttons shine by "); printf("%.2f\n", shone); page.needsDisplay = YES; }
        if (bares() && over != lets) { lets = over; bar.ignoresMouseEvents = !over; say(over ? "the mouse is over the lights\n" : "the mouse left the lights\n"); }
    }] forMode:NSRunLoopCommonModes];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 40 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ printf("too long\n"); exit(0); });
    [app run];
} return 0; }
