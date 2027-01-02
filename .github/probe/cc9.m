#import <Cocoa/Cocoa.h>
#import <objc/runtime.h>
static NSArray *content(void) { Class k = objc_getClass("AXCustomContent"); if (!k) return @[]; id c = ((id (*)(id, SEL, id, id))[k methodForSelector:@selector(customContentWithLabel:value:)])(k, @selector(customContentWithLabel:value:), @"description", @"Eight letters at least"); [c setValue:@1 forKey:@"importance"]; return @[c]; }
@interface Thing : NSObject { @public int way; __weak NSView *view; } @end
@implementation Thing
- (BOOL)accessibilityIsIgnored { return NO; }
- (NSArray *)accessibilityAttributeNames { NSMutableArray *n = [@[@"AXRole", @"AXTitle", @"AXParent", @"AXPosition", @"AXSize", @"AXWindow", @"AXTopLevelUIElement", @"AXRoleDescription", @"AXEnabled", @"AXFocused"] mutableCopy]; if (way == 2) [n addObject:@"AXCustomContent"]; return n; }
- (id)accessibilityAttributeValue:(NSString *)a {
    if ([a isEqual:@"AXRole"]) return @"AXButton"; if ([a isEqual:@"AXTitle"]) return [NSString stringWithFormat:@"Thing %d", way]; if ([a isEqual:@"AXParent"]) return view; if ([a isEqual:@"AXWindow"] || [a isEqual:@"AXTopLevelUIElement"]) return view.window;
    if ([a isEqual:@"AXPosition"]) return [NSValue valueWithPoint:NSMakePoint(100 + way * 100, 300)]; if ([a isEqual:@"AXSize"]) return [NSValue valueWithSize:NSMakeSize(80, 30)]; if ([a isEqual:@"AXEnabled"]) return @YES; if ([a isEqual:@"AXFocused"]) return @(way == 1);
    if ([a isEqual:@"AXCustomContent"] && way == 2) return [NSKeyedArchiver archivedDataWithRootObject:content() requiringSecureCoding:YES error:nil];
    if (![a isEqual:@"AXRoleDescription"]) printf("  asked for %s\n", a.UTF8String); return [a isEqual:@"AXRoleDescription"] ? @"button" : nil; }
- (NSArray *)accessibilityParameterizedAttributeNames { return @[]; }
- (NSArray *)accessibilityActionNames { return @[@"AXPress"]; }
- (BOOL)accessibilityIsAttributeSettable:(NSString *)a { return NO; }
- (id)accessibilityHitTest:(NSPoint)p { return self; }
- (id)accessibilityFocusedUIElement { return self; }
- (BOOL)accessibilityShouldUseUniqueId { return YES; }
@end
@interface First : Thing @end
@implementation First
- (NSArray *)accessibilityCustomContent { printf("  asked for accessibilityCustomContent\n"); return content(); }
@end
@interface View : NSView { @public NSArray *things; } @end
@implementation View
- (NSArray *)accessibilityChildren { return things; }
- (BOOL)isAccessibilityElement { return YES; }
- (NSString *)accessibilityRole { return @"AXGroup"; }
- (id)accessibilityFocusedUIElement { return things[0]; }
- (BOOL)acceptsFirstResponder { return YES; }
@end
static id get(AXUIElementRef x, NSString *n) { CFTypeRef out = NULL; return AXUIElementCopyAttributeValue(x, (__bridge CFStringRef)n, &out) == kAXErrorSuccess ? (__bridge_transfer id)out : nil; }
static void walk(AXUIElementRef x, int d) {
    NSString *t = get(x, @"AXTitle");
    if ([t isKindOfClass:NSString.class] && [t hasPrefix:@"Thing"]) {
        CFArrayRef names = NULL; AXUIElementCopyAttributeNames(x, &names); id v = get(x, @"AXCustomContent");
        printf("  %s: AXCustomContent %s its names, value %s", t.UTF8String, [(__bridge NSArray *)names containsObject:@"AXCustomContent"] ? "is among" : "is NOT among", v ? [[v className] UTF8String] : "none");
        if ([v isKindOfClass:NSData.class]) { NSString *s = [[NSString alloc] initWithData:v encoding:NSISOLatin1StringEncoding]; printf(", %lu bytes, %s the words", (unsigned long)[v length], [s containsString:@"Eight letters at least"] ? "with" : "without"); }
        printf("\n"); }
    if (d < 12) for (id y in (NSArray *)get(x, @"AXChildren")) walk((__bridge AXUIElementRef)y, d + 1); }
int main(int n, char **a) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (atoi(a[1])) { walk(AXUIElementCreateApplication(atoi(a[1])), 0); return 0; }
    printf("  AXCustomContent is %s with AppKit alone\n", objc_getClass("AXCustomContent") ? "there" : "NOT there");
    NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 500, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; w.title = @"cc9"; View *v = [View new];
    Thing *one = [First new], *two = [Thing new], *three = [Thing new]; one->way = 1; two->way = 2; three->way = 3; for (Thing *t in @[one, two, three]) t->view = v; v->things = @[one, two, three];
    w.contentView = v; [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:v]; [app activateIgnoringOtherApps:YES]; [app run]; } }
