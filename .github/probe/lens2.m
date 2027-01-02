#import <Cocoa/Cocoa.h>
extern int sandbox_init(const char *rules, uint64_t flags, char **why);
extern int CGSMainConnectionID(void); extern int CGSGetZoomParameters(int c, CGPoint *p, double *f, bool *s);
static void lens(const char *what) { CGPoint p; double f; bool s; CGSGetZoomParameters(CGSMainConnectionID(), &p, &f, &s); printf("    %s: %g times at %g,%g\n", what, f, p.x, p.y); fflush(stdout); }
int main(int argc, char **argv) { @autoreleasepool {
    if (argc > 3) { NSString *r = [NSString stringWithContentsOfFile:@(argv[3]) encoding:NSUTF8StringEncoding error:nil]; char *why = NULL; int e = sandbox_init(r.UTF8String, 0, &why); printf("    locked in: %d %s\n", e, why ?: ""); }
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(30, 300, 300, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    double x = atof(argv[1]), y = atof(argv[2]);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 1200 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        lens("before"); printf("    in front: %d, Zoom is on: %d\n", NSApp.isActive, UAZoomEnabled());
        CGRect r = CGRectMake(x, y, 1, 16); OSStatus e = UAZoomChangeFocus(&r, &r, kUAZoomFocusTypeInsertionPoint); printf("    told it %g,%g: %d\n", x, y, (int)e);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 900 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ lens("after"); exit(0); });
    });
    [NSApp run];
} return 0; }
