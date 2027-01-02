#import <Cocoa/Cocoa.h>
extern int CGSMainConnectionID(void);
extern CFArrayRef CGSCopyManagedDisplaySpaces(int);
extern CFArrayRef CGSCopySpacesForWindows(int, int, CFArrayRef);
static NSWindow *w;
@interface Without : NSObject <NSKeyedArchiverDelegate>
@end
@implementation Without
- (id)archiver:(NSKeyedArchiver *)a willEncodeObject:(id)x { if (![x isKindOfClass:NSResponder.class]) return x; printf("    left out: %s\n", NSStringFromClass([x class]).UTF8String); return nil; }
@end
static Without *without;
static void where(NSString *when) {
    int line = CGSMainConnectionID(), n = 0; NSMutableDictionary *names = [NSMutableDictionary dictionary]; NSMutableArray *all = [NSMutableArray array];
    for (NSDictionary *d in (__bridge_transfer NSArray *)CGSCopyManagedDisplaySpaces(line)) for (NSDictionary *s in d[@"Spaces"]) {
        names[s[@"ManagedSpaceID"]] = [NSString stringWithFormat:@"%d", ++n];
        [all addObject:[NSString stringWithFormat:@"%d%@%@", n, [s[@"type"] intValue] == 4 ? @" full" : @"", [s[@"ManagedSpaceID"] isEqual:d[@"Current Space"][@"ManagedSpaceID"]] ? @" (shows)" : @""]]; }
    NSMutableArray *on = [NSMutableArray array]; for (id s in (__bridge_transfer NSArray *)CGSCopySpacesForWindows(line, 7, (__bridge CFArrayRef)@[@(w.windowNumber)])) [on addObject:names[s] ?: @"?"];
    printf("    %s: desktops %s; the window is on %s, %s%s at %.0f,%.0f %.0fx%.0f\n", when.UTF8String, [all componentsJoinedByString:@", "].UTF8String, [on componentsJoinedByString:@"+"].UTF8String, w.styleMask & NSWindowStyleMaskFullScreen ? "full" : "not full", w.zoomed ? ", zoomed" : "", w.frame.origin.x, w.frame.origin.y, w.frame.size.width, w.frame.size.height); fflush(stdout);
}
static void after(double s, void (^f)(void)) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(s * 1e9)), dispatch_get_main_queue(), f); }
int main(int c, char **v) { @autoreleasepool {
    NSString *what = @(v[1]), *file = @(v[2]); BOOL full = c > 3 && !strcmp(v[3], "full"); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 500, 300) styleMask:15 backing:NSBackingStoreBuffered defer:NO]; w.releasedWhenClosed = NO; w.title = @"State"; w.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary;
    if (![what isEqual:@"save"] && ![what isEqual:@"plain"]) {
        NSError *e = nil; NSData *d = [NSData dataWithContentsOfFile:file]; NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData:d error:&e]; u.requiresSecureCoding = YES;
        printf("    %lu bytes%s\n", d.length, e ? e.description.UTF8String : "");
        void (^give)(void) = ^{ @try { [w restoreStateWithCoder:u]; } @catch (NSException *e) { printf("    it said no: %s\n", e.reason.UTF8String); } };
        if ([what isEqual:@"load"]) give(); else after(1, ^{ give(); where(@"given back late"); }); }
    const char *how = c > 3 ? v[3] : "";
    if (!strcmp(how, "front")) [w orderFront:nil]; else if (!strcmp(how, "back")) [w orderBack:nil]; else if (!strcmp(how, "soon")) { [w orderFront:nil]; after(1, ^{ where(@"before the keyboard"); [NSApp activateIgnoringOtherApps:YES]; [w makeKeyAndOrderFront:nil]; }); }
    else { [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; }
    where(@"at once");
    if (full) after(1, ^{ [w toggleFullScreen:nil]; });
    after(4, ^{ where(@"after four seconds");
        if ([what isEqual:@"save"]) { NSKeyedArchiver *a = [[NSKeyedArchiver alloc] initRequiringSecureCoding:YES]; without = [Without new]; a.delegate = without; @try { [w encodeRestorableStateWithCoder:a]; } @catch (NSException *e) { printf("    it said no: %s\n", e.reason.UTF8String); } [a finishEncoding]; [a.encodedData writeToFile:file atomically:YES];
            printf("    %lu bytes written\n", a.encodedData.length);
            NSDictionary *d = [NSPropertyListSerialization propertyListWithData:a.encodedData options:0 format:nil error:nil]; printf("    keys: %s\n", [[[d[@"$top"] allKeys] sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@" "].UTF8String);
            fflush(stdout); }
        exit(0); });
    [NSApp run];
} return 0; }
