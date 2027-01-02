#import <Cocoa/Cocoa.h>
extern int sandbox_init(const char *rules, uint64_t flags, char **why); extern int CGSMainConnectionID(void); extern int CGSGetZoomParameters(int c, CGPoint *p, double *f, bool *s);
static void lens(NSString *what) { CGPoint p; double f; bool s; CGSGetZoomParameters(CGSMainConnectionID(), &p, &f, &s); printf("    %s: %g times at %g,%g\n", what.UTF8String, f, p.x, p.y); fflush(stdout); }
@interface Own : NSView @end
@implementation Own
- (BOOL)acceptsFirstResponder { return YES; }
- (void)keyDown:(NSEvent *)e {
    static int n = 0; int k = n++; CGPoint to[2] = { { 95, 700 }, { 900, 100 } }; CGPoint t = to[k % 2]; CGRect caret = CGRectMake(t.x, t.y, 1, 16), field = CGRectMake(t.x - 20, t.y - 10, 300, 60), flat = CGRectMake(t.x, t.y, 0, 16), wide = CGRectMake(t.x, t.y, 10, 16);
    NSString *how = nil; OSStatus s = 0;
    switch (k / 2) {
        case 0: how = @"both the caret, insertion point"; s = UAZoomChangeFocus(&caret, &caret, kUAZoomFocusTypeInsertionPoint); break;
        case 1: how = @"the field and the caret, insertion point"; s = UAZoomChangeFocus(&field, &caret, kUAZoomFocusTypeInsertionPoint); break;
        case 2: how = @"the caret and nothing, insertion point"; s = UAZoomChangeFocus(&caret, NULL, kUAZoomFocusTypeInsertionPoint); break;
        case 3: how = @"both the caret, other"; s = UAZoomChangeFocus(&caret, &caret, kUAZoomFocusTypeOther); break;
        case 4: how = @"the field and nothing, other"; s = UAZoomChangeFocus(&field, NULL, kUAZoomFocusTypeOther); break;
        case 5: how = @"both without a width, insertion point"; s = UAZoomChangeFocus(&flat, &flat, kUAZoomFocusTypeInsertionPoint); break;
        case 6: how = @"both ten wide, insertion point"; s = UAZoomChangeFocus(&wide, &wide, kUAZoomFocusTypeInsertionPoint); break;
        case 7: how = @"twice in a row, insertion point"; UAZoomChangeFocus(&caret, &caret, kUAZoomFocusTypeInsertionPoint); s = UAZoomChangeFocus(&caret, &caret, kUAZoomFocusTypeInsertionPoint); break;
        default: return;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 700 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ lens([NSString stringWithFormat:@"%g,%g %@ (%d)", t.x, t.y, how, (int)s]); });
}
@end
int main(int argc, char **argv) { @autoreleasepool {
    freopen("/tmp/lens3.txt", "a", stdout);
    if (argc > 1) { NSString *r = [NSString stringWithContentsOfFile:@(argv[1]) encoding:NSUTF8StringEncoding error:nil]; char *why = NULL; int e = sandbox_init(r.UTF8String, 0, &why); printf("  %s: locked in: %d %s\n", argv[1], e, why ?: ""); }
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(30, 40, 900, 640) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; Own *v = [Own new]; w.contentView = v;
    [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:v]; [NSApp activateIgnoringOtherApps:YES];
    double at = 24; if (argc > 1) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 6500 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ exit(0); }); printf("    bundle %s\n", NSBundle.mainBundle.bundleIdentifier.UTF8String ?: "none");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, at * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
        NSTextView *t = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 900, 640)]; t.string = @"One\nTwo\nThree\nFour\nFive\nSix\nSeven\nEight\nNine\nTen"; w.contentView = t; [w makeFirstResponder:t]; [t setSelectedRange:NSMakeRange(0, 0)]; lens(@"a text view of Apple's is there");
        for (int k = 1; k <= 6; k++) dispatch_after(dispatch_time(DISPATCH_TIME_NOW, k * 1100 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ NSRect r = [t firstRectForCharacterRange:t.selectedRange actualRange:nil]; lens([NSString stringWithFormat:@"its caret at %g,%g", r.origin.x, NSMaxY(NSScreen.screens[0].frame) - NSMaxY(r)]); });
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 7600 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ exit(0); });
    });
    [NSApp run];
} return 0; }
