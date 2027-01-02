#import <Cocoa/Cocoa.h>
#import <dlfcn.h>
#import <signal.h>
static int way, turn;
@interface Thing : NSObject { @public int k, of; NSView *view; } @end
@implementation Thing
- (BOOL)accessibilityIsIgnored { return NO; }
- (NSArray *)accessibilityAttributeNames { return @[@"AXRole", @"AXTitle", @"AXParent", @"AXPosition", @"AXSize", @"AXWindow", @"AXTopLevelUIElement", @"AXRoleDescription", @"AXEnabled", @"AXFocused"]; }
- (id)accessibilityAttributeValue:(NSString *)a {
    if ([a isEqual:@"AXRole"]) return @"AXButton"; if ([a isEqual:@"AXTitle"]) return [NSString stringWithFormat:@"Thing %d of turn %d", k, of]; if ([a isEqual:@"AXParent"]) return view; if ([a isEqual:@"AXWindow"] || [a isEqual:@"AXTopLevelUIElement"]) return view.window;
    if ([a isEqual:@"AXPosition"]) return [NSValue valueWithPoint:NSMakePoint(100 + k * 90, 300)]; if ([a isEqual:@"AXSize"]) return [NSValue valueWithSize:NSMakeSize(80, 30)]; if ([a isEqual:@"AXEnabled"]) return @YES; return [a isEqual:@"AXRoleDescription"] ? @"button" : nil; }
- (NSArray *)accessibilityParameterizedAttributeNames { return @[]; }
- (NSArray *)accessibilityActionNames { return @[]; }
- (BOOL)accessibilityIsAttributeSettable:(NSString *)a { return NO; }
- (id)accessibilityHitTest:(NSPoint)p { return self; }
- (id)accessibilityFocusedUIElement { return self; }
- (BOOL)accessibilityShouldUseUniqueId { return YES; }
@end
@interface View : NSView { @public NSMutableDictionary *things; } @end
@implementation View
- (NSArray *)accessibilityChildren { return [things.allValues sortedArrayUsingComparator:^(Thing *a, Thing *b) { return a->k < b->k ? NSOrderedAscending : NSOrderedDescending; }]; }
- (BOOL)isAccessibilityElement { return YES; }
- (NSString *)accessibilityRole { return @"AXGroup"; }
@end
static void renew(View *v) {
    void (*forget)(id) = dlsym(RTLD_DEFAULT, "NSAccessibilityUnregisterUniqueIdForUIElement"); NSMutableSet *was = [NSMutableSet set]; int same = 0;
    for (id key in v->things.allKeys) { Thing *t = v->things[key]; [was addObject:[NSString stringWithFormat:@"%p", t]]; if (way < 3) NSAccessibilityPostNotification(t, @"AXUIElementDestroyed"); if (way < 2 && forget) forget(t); [v->things removeObjectForKey:key]; }
    turn++;
    for (int i = 0; i < 6; i++) { Thing *t = [Thing new]; t->k = i; t->of = turn; t->view = v; v->things[@(i)] = t; [t release]; if ([was containsObject:[NSString stringWithFormat:@"%p", t]]) same++; }
    if (turn > 1) printf("  turn %d: %d of 6 new things are where an old one was in memory%s\n", turn, same, forget ? "" : ", no function to give a number back"); }
static NSArray *kids(AXUIElementRef x) { CFTypeRef out = NULL; return AXUIElementCopyAttributeValue(x, (CFStringRef)@"AXChildren", &out) == kAXErrorSuccess ? [(id)out autorelease] : nil; }
static NSString *title(id x) { CFTypeRef out = NULL; return AXUIElementCopyAttributeValue((AXUIElementRef)x, (CFStringRef)@"AXTitle", &out) == kAXErrorSuccess ? [(id)out autorelease] : @"?"; }
static NSArray *things(AXUIElementRef x, int d) { NSMutableArray *out = [NSMutableArray array]; for (id y in kids(x)) { if ([title(y) hasPrefix:@"Thing"]) [out addObject:y]; else if (d < 8) [out addObjectsFromArray:things((AXUIElementRef)y, d + 1)]; } return out; }
int main(int n, char **a) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); int pid = atoi(a[1]);
    if (pid) { NSMutableArray *gone = [NSMutableArray array]; NSArray *now = things(AXUIElementCreateApplication(pid), 0); int same = 0, all = 0; printf("  %lu things to begin with\n", (unsigned long)now.count);
        for (int t = 0; t < 40; t++) { @autoreleasepool { [gone addObjectsFromArray:now]; kill(pid, SIGUSR1); usleep(120000); now = [things(AXUIElementCreateApplication(pid), 0) retain];
            for (id y in now) { all++; NSUInteger k = [gone indexOfObjectPassingTest:^BOOL(id o, NSUInteger i, BOOL *s) { return CFEqual(o, y); }]; if (k != NSNotFound) { same++; if (same < 6) printf("  turn %d: “%s” is the same to macOS as thing %lu that went\n", t, title(y).UTF8String, (unsigned long)k); } } } }
        printf("  %d of %d new things are the same to macOS as one that is gone\n", same, all); return 0; }
    way = atoi(a[2]); NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 700, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.title = @"ids10"; View *v = [View new]; v->things = [NSMutableDictionary new]; renew(v);
    w.contentView = v; [w makeKeyAndOrderFront:nil]; signal(SIGUSR1, SIG_IGN);
    dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGUSR1, 0, dispatch_get_main_queue()); dispatch_source_set_event_handler(s, ^{ renew(v); }); dispatch_resume(s); [app activateIgnoringOtherApps:YES]; [app run]; } }
