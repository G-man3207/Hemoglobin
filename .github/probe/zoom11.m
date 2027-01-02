#import <Cocoa/Cocoa.h>
static NSString *is(NSWindow *w) { NSRect r = w.frame; return [NSString stringWithFormat:@"%.0f,%.0f %.0fx%.0f %@", r.origin.x, r.origin.y, r.size.width, r.size.height, w.isZoomed ? @"zoomed" : @"-"]; }
int main(void) { @autoreleasepool {
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; NSRect v = NSScreen.mainScreen.visibleFrame; printf("  room: %.0f,%.0f %.0fx%.0f\n", v.origin.x, v.origin.y, v.size.width, v.size.height);
    for (NSArray *c in @[@[@"smaller", @300, @200], @[@"2 points less", @2, @2], @[@"just as large", @0, @0]]) for (int out = 0; out < 2; out++) {
        NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 400, 300) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable | NSWindowStyleMaskFullSizeContentView backing:NSBackingStoreBuffered defer:NO];
        w.toolbar = [[NSToolbar alloc] initWithIdentifier:@"x"]; w.toolbarStyle = NSWindowToolbarStyleUnifiedCompact; w.releasedWhenClosed = NO;
        [w setFrame:NSMakeRect(v.origin.x, v.origin.y + [c[2] doubleValue], v.size.width - [c[1] doubleValue], v.size.height - [c[2] doubleValue]) display:NO];
        if (out) { [w makeKeyAndOrderFront:nil]; [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.8]]; }
        NSString *a = is(w); [w zoom:nil]; [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.8]]; NSString *b = is(w); [w zoom:nil]; [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.8]];
        printf("  %s, %s: %s | zoom: %s | and again: %s\n", [c[0] UTF8String], out ? "on the screen" : "not there yet", a.UTF8String, b.UTF8String, is(w).UTF8String); [w close]; }
} return 0; }
