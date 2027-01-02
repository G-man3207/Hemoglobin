#import <Cocoa/Cocoa.h>
#import <dlfcn.h>
#import <signal.h>
static int mend, turn; static void (*forget)(id);
@interface Thing : NSObject { @public int of, k; NSView *view; long pad[8]; } @end
@implementation Thing
- (BOOL)accessibilityIsIgnored { return NO; }
- (NSArray *)accessibilityAttributeNames { return @[@"AXRole", @"AXTitle", @"AXParent", @"AXPosition", @"AXSize", @"AXWindow", @"AXTopLevelUIElement", @"AXRoleDescription", @"AXEnabled", @"AXFocused"]; }
- (id)accessibilityAttributeValue:(NSString *)a {
    if ([a isEqual:@"AXRole"]) return @"AXButton"; if ([a isEqual:@"AXTitle"]) return [NSString stringWithFormat:@"Thing %d of turn %d", k, of]; if ([a isEqual:@"AXParent"]) return view; if ([a isEqual:@"AXWindow"] || [a isEqual:@"AXTopLevelUIElement"]) return view.window;
    if ([a isEqual:@"AXPosition"]) return [NSValue valueWithPoint:NSMakePoint(100, 300)]; if ([a isEqual:@"AXSize"]) return [NSValue valueWithSize:NSMakeSize(80, 30)]; if ([a isEqual:@"AXEnabled"]) return @YES; return [a isEqual:@"AXRoleDescription"] ? @"button" : nil; }
- (NSArray *)accessibilityParameterizedAttributeNames { return @[]; }
- (NSArray *)accessibilityActionNames { return @[]; }
- (BOOL)accessibilityIsAttributeSettable:(NSString *)a { return NO; }
- (id)accessibilityHitTest:(NSPoint)p { return self; }
- (id)accessibilityFocusedUIElement { return self; }
- (BOOL)accessibilityShouldUseUniqueId { return YES; }
@end
@interface View : NSView { @public Thing *now; } @end
@implementation View
- (NSArray *)accessibilityChildren { return now ? @[now] : @[]; }
- (BOOL)isAccessibilityElement { return YES; }
- (NSString *)accessibilityRole { return @"AXGroup"; }
- (id)accessibilityFocusedUIElement { return now; }
- (BOOL)acceptsFirstResponder { return YES; }
@end
static Thing *make(View *v) { Thing *t = [Thing new]; if (mend && forget) forget(t); t->view = v; t->of = turn; return t; }
static void renew(View *v) { @autoreleasepool {
    Thing *old = v->now; void *at = old; turn++;
    if (old) { NSAccessibilityPostNotification(old, NSAccessibilityFocusedUIElementChangedNotification); v->now = nil; NSAccessibilityPostNotification(old, @"AXUIElementDestroyed"); if (forget) forget(old); [old release]; }
    } @autoreleasepool { Thing *old = nil; (void)old; static void *was; static Thing *spare[400]; int n = 0, same = 0; void *want = was;
    for (; n < 400; n++) { spare[n] = make(v); if (spare[n] == want) { same = 1; n++; break; } }
    v->now = [spare[n - 1] retain]; for (int i = 0; i < n; i++) [spare[i] release]; was = v->now; printf("turn %d: new one %s where the last was, after %d\n", turn, same ? "lies" : "does NOT lie", n);
    NSAccessibilityPostNotification(v->now, NSAccessibilityFocusedUIElementChangedNotification); } }
static id get(id x, NSString *n, int *e) { CFTypeRef out = NULL; *e = AXUIElementCopyAttributeValue((AXUIElementRef)x, (CFStringRef)n, &out); return *e == 0 ? [(id)out autorelease] : nil; }
int main(int n, char **a) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); int pid = atoi(a[1]); forget = dlsym(RTLD_DEFAULT, "NSAccessibilityUnregisterUniqueIdForUIElement");
    if (pid) { int bad = 0, all = 0; id app = (id)AXUIElementCreateApplication(pid);
        for (int t = 0; t < 60; t++) { @autoreleasepool { kill(pid, SIGUSR1); usleep(90000); int e; id x = get(app, @"AXFocusedUIElement", &e); all++; if (!x) { bad++; printf("  turn %d: nothing has the focus, error %d\n", t, e); continue; }
            NSString *title = get(x, @"AXTitle", &e); int e2; id up = get(x, @"AXParent", &e2); if (!title || !up) { bad++; if (bad < 6) printf("  turn %d: what has the focus doesn't answer: title error %d, parent error %d\n", t, e, e2); } } }
        printf("  %d of %d new things can't be asked\n", bad, all); return 0; }
    mend = atoi(a[2]); NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 700, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.title = @"ids11"; View *v = [View new];
    w.contentView = v; [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:v]; signal(SIGUSR1, SIG_IGN);
    dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGUSR1, 0, dispatch_get_main_queue()); dispatch_source_set_event_handler(s, ^{ renew(v); }); dispatch_resume(s); [app activateIgnoringOtherApps:YES]; [app run]; } }
