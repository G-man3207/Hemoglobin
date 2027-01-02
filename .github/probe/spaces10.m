#import <Cocoa/Cocoa.h>
extern int CGSMainConnectionID(void);
extern CFArrayRef CGSCopyManagedDisplaySpaces(int);
extern CFArrayRef CGSCopySpacesForWindows(int, int, CFArrayRef);
int main(int c, char **v) { @autoreleasepool {
    int line = CGSMainConnectionID(), n = 0; NSMutableDictionary *names = [NSMutableDictionary dictionary]; NSMutableArray *all = [NSMutableArray array];
    for (NSDictionary *d in (__bridge_transfer NSArray *)CGSCopyManagedDisplaySpaces(line)) for (NSDictionary *s in d[@"Spaces"]) {
        names[s[@"ManagedSpaceID"]] = [NSString stringWithFormat:@"%d", ++n];
        [all addObject:[NSString stringWithFormat:@"%d%@%@", n, [s[@"type"] intValue] == 4 ? @" full screen" : @"", [s[@"ManagedSpaceID"] isEqual:d[@"Current Space"][@"ManagedSpaceID"]] ? @" (shows)" : @""]]; }
    printf("      desktops: %s\n", [all componentsJoinedByString:@", "].UTF8String);
    for (NSDictionary *w in (__bridge_transfer NSArray *)CGWindowListCopyWindowInfo(kCGWindowListOptionAll | kCGWindowListExcludeDesktopElements, kCGNullWindowID)) {
        BOOL is_ours = NO; for (int i = 1; i < c; i++) if ([w[(id)kCGWindowOwnerName] isEqual:@(v[i])]) is_ours = YES;
        CGRect r; CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(id)kCGWindowBounds], &r);
        if (!is_ours || [w[(id)kCGWindowLayer] intValue] || r.size.width < 250 || r.size.height < 150 || [w[(id)kCGWindowAlpha] doubleValue] == 0) continue;
        NSArray *on = (__bridge_transfer NSArray *)CGSCopySpacesForWindows(line, 7, (__bridge CFArrayRef)@[w[(id)kCGWindowNumber]]); if (!on.count) continue;
        NSMutableArray *where = [NSMutableArray array]; for (id s in on) [where addObject:names[s] ?: @"?"];
        printf("      on desktop %s: \"%s\" at %.0f,%.0f %.0fx%.0f\n", [where componentsJoinedByString:@"+"].UTF8String, [w[(id)kCGWindowName] ?: @"" UTF8String], r.origin.x, r.origin.y, r.size.width, r.size.height); }
} return 0; }
