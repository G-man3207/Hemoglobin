#import <Cocoa/Cocoa.h>
#import <dlfcn.h>
#import <signal.h>
static int mend, turn, way; static void drop(id view); static void (*forget)(id);
@interface Thing : NSObject { @public int of, k, gone; NSView *view; long pad[8]; } @end
@implementation Thing
- (BOOL)accessibilityIsIgnored { return NO; }
- (NSArray *)accessibilityAttributeNames { return @[@"AXRole", @"AXTitle", @"AXParent", @"AXPosition", @"AXSize", @"AXWindow", @"AXTopLevelUIElement", @"AXRoleDescription", @"AXEnabled", @"AXFocused"]; }
- (id)accessibilityAttributeValue:(NSString *)a {
    if ([a isEqual:@"AXTitle"] && of % 2 == 1 && !gone) { drop(view); return nil; } if (gone) return nil;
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
static void *was;
static void drop(id view) { View *v = view; Thing *old = v->now; was = old; [[old retain] autorelease]; old->gone = 1; v->now = nil; NSAccessibilityPostNotification(old, @"AXUIElementDestroyed"); if (forget) forget(old); [old release]; }
static void renew(View *v) { @autoreleasepool { static Thing *spare[400]; int n = 0, same = 0; void *want = was; if (v->now) drop(v); turn++;
    for (; n < 400; n++) { spare[n] = make(v); if (turn % 2 == 0 && spare[n] == want) { same = 1; n++; break; } if (turn % 2 == 1) { n++; break; } }
    v->now = [spare[n - 1] retain]; for (int i = 0; i < n; i++) [spare[i] release]; if (turn % 2 == 0) printf("new one %s where the last was\n", same ? "lies" : "does NOT lie");
    NSAccessibilityPostNotification(v->now, NSAccessibilityFocusedUIElementChangedNotification); } }
static id get(id x, NSString *n, int *e) { CFTypeRef out = NULL; *e = AXUIElementCopyAttributeValue((AXUIElementRef)x, (CFStringRef)n, &out); return *e == 0 ? [(id)out autorelease] : nil; }
int main(int n, char **a) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); int pid = atoi(a[1]); forget = dlsym(RTLD_DEFAULT, "NSAccessibilityUnregisterUniqueIdForUIElement");
    if (pid) { int bad = 0, all = 0, none = 0; id app = (id)AXUIElementCreateApplication(pid);
        for (int t = 0; t < 60; t++) { @autoreleasepool { int e; kill(pid, SIGUSR1); usleep(60000); id x = get(app, @"AXFocusedUIElement", &e); if (!x) none++;
            if (x && atoi(a[2]) == 0) get(x, @"AXTitle", &e); else if (x) { CFArrayRef out = NULL; e = AXUIElementCopyMultipleAttributeValues((AXUIElementRef)x, (CFArrayRef)@[@"AXRole", @"AXTitle", @"AXParent", @"AXPosition", @"AXSize", @"AXFocused", @"AXWindow"], 0, &out); }
            usleep(20000); kill(pid, SIGUSR1); usleep(60000); all++; id y = get(app, @"AXFocusedUIElement", &e); if (!y) { bad++; if (bad < 6) printf("  turn %d: nothing has the focus, error %d\n", t, e); continue; }
            int e2; NSString *title = get(y, @"AXTitle", &e); id up = get(y, @"AXParent", &e2); if (!title || !up) { bad++; if (bad < 6) printf("  turn %d: what has the focus doesn't answer: title error %d, parent error %d; %s\n", t, e, e2, [[(id)CFCopyDescription((AXUIElementRef)y) description] UTF8String]); } } }
        printf("  %d of %d new things can't be asked; %d times nothing was there to be asked away\n", bad, all, none); return 0; }
    mend = atoi(a[2]); NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 700, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.title = @"ids11"; View *v = [View new];
    w.contentView = v; [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:v]; signal(SIGUSR1, SIG_IGN);
    dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGUSR1, 0, dispatch_get_main_queue()); dispatch_source_set_event_handler(s, ^{ renew(v); }); dispatch_resume(s); [app activateIgnoringOtherApps:YES]; [app run]; } }
