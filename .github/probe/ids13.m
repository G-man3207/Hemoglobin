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
    for (int i = 0; i < 150; i++) { Thing *t = [Thing new]; t->k = i; t->of = turn; t->view = v; v->things[@(i)] = t; [t release]; if ([was containsObject:[NSString stringWithFormat:@"%p", t]]) same++; }
    if (0) printf("  turn %d: %d of 6 new things are where an old one was in memory%s\n", turn, same, forget ? "" : ", no function to give a number back"); }
static NSArray *kids(AXUIElementRef x) { CFTypeRef out = NULL; return AXUIElementCopyAttributeValue(x, (CFStringRef)@"AXChildren", &out) == kAXErrorSuccess ? [(id)out autorelease] : nil; }
static NSString *title(id x) { CFTypeRef out = NULL; return AXUIElementCopyAttributeValue((AXUIElementRef)x, (CFStringRef)@"AXTitle", &out) == kAXErrorSuccess ? [(id)out autorelease] : @"?"; }
static NSArray *things(AXUIElementRef x, int d) { NSMutableArray *out = [NSMutableArray array]; for (id y in kids(x)) { if ([title(y) hasPrefix:@"Thing"]) [out addObject:y]; else if (d < 8) [out addObjectsFromArray:things((AXUIElementRef)y, d + 1)]; } return out; }
int main(int n, char **a) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0); int pid = atoi(a[1]);
    if (pid) { CFMutableDictionaryRef known = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks); int again = 0, all = 0, silent = 0, near[8] = {0}; NSMutableArray *hashes = [NSMutableArray array];
        for (int t = 0; t < 130; t++) { @autoreleasepool { NSArray *now = things(AXUIElementCreateApplication(pid), 0); int fresh = 0;
            for (id y in now) { NSString *n = title(y); if ([n isEqual:@"?"]) { silent++; continue; } all++; if (hashes.count < 12) [hashes addObject:[NSString stringWithFormat:@"%lx", (unsigned long)CFHash(y)]];
                NSString *was = (id)CFDictionaryGetValue(known, (CFTypeRef)y); if (was && ![was isEqual:n]) { again++; int ago = t - [[was componentsSeparatedByString:@"turn "][1] intValue]; near[ago < 1 ? 0 : ago < 2 ? 1 : ago < 5 ? 2 : ago < 20 ? 3 : ago < 60 ? 4 : 5]++; if (again < 6) printf("  “%s” has the number that “%s” had\n", n.UTF8String, was.UTF8String); }
                CFDictionarySetValue(known, (CFTypeRef)y, (CFTypeRef)n); fresh++; }
            kill(pid, SIGUSR1); usleep(40000); } }
        printf("  %d things asked, %d have a number that another one had before (so many turns ago: 0: %d, 1: %d, to 5: %d, to 20: %d, to 60: %d, more: %d), %d don't answer; hashes %s\n", all, again, near[0], near[1], near[2], near[3], near[4], near[5], silent, [[hashes componentsJoinedByString:@" "] UTF8String]); return 0; }
    way = atoi(a[2]); NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 700, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.title = @"ids10"; View *v = [View new]; v->things = [NSMutableDictionary new]; renew(v);
    w.contentView = v; [w makeKeyAndOrderFront:nil]; signal(SIGUSR1, SIG_IGN);
    dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_SIGNAL, SIGUSR1, 0, dispatch_get_main_queue()); dispatch_source_set_event_handler(s, ^{ renew(v); }); dispatch_resume(s); [app activateIgnoringOtherApps:YES]; [app run]; } }
