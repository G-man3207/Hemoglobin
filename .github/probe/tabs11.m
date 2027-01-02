#import <Cocoa/Cocoa.h>
extern int CGSMainConnectionID(void);
extern CFArrayRef CGSCopySpacesForWindows(int, int, CFArrayRef);
static id get(id x, NSString *name) { CFTypeRef out = NULL; return AXUIElementCopyAttributeValue((__bridge AXUIElementRef)x, (__bridge CFStringRef)name, &out) == kAXErrorSuccess ? CFBridgingRelease(out) : nil; }
static void set(id x, NSString *name, BOOL to) { AXUIElementSetAttributeValue((__bridge AXUIElementRef)x, (__bridge CFStringRef)name, to ? kCFBooleanTrue : kCFBooleanFalse); }
static void key(CGKeyCode c, CGEventFlags f) { for (int i = 0; i < 2; i++) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, c, !i); CGEventSetFlags(e, f); CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(20000); } }
static NSString *head(NSString *t) { return [t componentsSeparatedByString:@"|"][0]; }
static NSString *title(id w) { return [[get(w, @"AXTitle") ?: @"gone" componentsSeparatedByString:@" — Hemoglobin"][0] description]; }
int main(int c, char **v) { @autoreleasepool {
    BOOL looks = c > 1; NSMutableArray *all = [NSMutableArray array];
    for (NSRunningApplication *a in NSWorkspace.sharedWorkspace.runningApplications) {
        if (![a.executableURL.lastPathComponent isEqual:@"hemo"] || a.activationPolicy != NSApplicationActivationPolicyRegular) continue;
        id app = CFBridgingRelease(AXUIElementCreateApplication(a.processIdentifier)); AXUIElementSetMessagingTimeout((__bridge AXUIElementRef)app, 5);
        if (!looks) { set(app, @"AXFrontmost", YES); usleep(300000); }
        id front = get(app, @"AXFocusedWindow") ?: get(app, @"AXMainWindow");
        for (id w in get(app, @"AXWindows")) {
            CGPoint p = {0}; CGSize s = {0}; id at = get(w, @"AXPosition"), size = get(w, @"AXSize");
            if (at) AXValueGetValue((__bridge AXValueRef)at, kAXValueTypeCGPoint, &p);
            if (size) AXValueGetValue((__bridge AXValueRef)size, kAXValueTypeCGSize, &s);
            BOOL small = [get(w, @"AXMinimized") boolValue], full = [get(w, @"AXFullScreen") boolValue]; NSMutableArray *tabs = [NSMutableArray array], *heads = [NSMutableArray array];
            NSMutableDictionary *one = [@{@"title": title(w), @"at": [NSString stringWithFormat:@"%.0f,%.0f", p.x, p.y], @"size": [NSString stringWithFormat:@"%.0fx%.0f", s.width, s.height], @"is": [NSString stringWithFormat:@"%@%@%@", small ? @"minimised " : @"", full ? @"full " : @"", front && CFEqual((__bridge CFTypeRef)front, (__bridge CFTypeRef)w) ? @"front" : @""], @"tabs": tabs} mutableCopy]; [all addObject:one];
            if (looks) continue;
            if (small) { set(w, @"AXMinimized", NO); usleep(1200000); }
            AXUIElementPerformAction((__bridge AXUIElementRef)w, kAXRaiseAction); set(w, @"AXMain", YES); set(app, @"AXFrontmost", YES); usleep(full ? 1800000 : 600000);
            for (int i = 0; i < 9; i++) {
                NSString *t = title(w); if ([heads containsObject:head(t)]) break;
                [tabs addObject:t]; [heads addObject:head(t)]; key(124, kCGEventFlagMaskCommand | kCGEventFlagMaskAlternate);
                for (int k = 0; k < 20 && [title(w) isEqual:t]; k++) usleep(50000);
                usleep(600000); }
        }
        for (NSDictionary *w in CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionAll | kCGWindowListExcludeDesktopElements, kCGNullWindowID))) {
            CGRect r; CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(id)kCGWindowBounds], &r); NSString *t = [w[(id)kCGWindowName] ?: @"" componentsSeparatedByString:@" — Hemoglobin"][0];
            if ([w[(id)kCGWindowOwnerPID] intValue] != a.processIdentifier || [w[(id)kCGWindowLayer] intValue] || r.size.width < 250 || r.size.height < 150 || !t.length || [w[(id)kCGWindowIsOnscreen] boolValue]) continue;
            BOOL known = NO; for (NSDictionary *o in all) if ([head(o[@"title"]) isEqual:head(t)] || [o[@"tabs"] containsObject:t]) known = YES;
            NSArray *on = CFBridgingRelease(CGSCopySpacesForWindows(CGSMainConnectionID(), 7, (__bridge CFArrayRef)@[w[(id)kCGWindowNumber]]));
            if (!known && on.count) [all addObject:@{@"title": t, @"at": [NSString stringWithFormat:@"%.0f,%.0f", r.origin.x, r.origin.y], @"size": [NSString stringWithFormat:@"%.0fx%.0f", r.size.width, r.size.height], @"is": @"elsewhere", @"tabs": @[t]}]; }
        if (!looks && front) { AXUIElementPerformAction((__bridge AXUIElementRef)front, kAXRaiseAction); set(front, @"AXMain", YES); usleep(400000); }
    }
    puts([[NSString alloc] initWithData:[NSJSONSerialization dataWithJSONObject:all options:0 error:nil] encoding:NSUTF8StringEncoding].UTF8String);
} return 0; }
