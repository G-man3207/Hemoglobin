#import <Cocoa/Cocoa.h>
int main(int c, char **v) { @autoreleasepool {
    double from = NSProcessInfo.processInfo.systemUptime, end = from + atof(v[1]); NSString *last = nil;
    while (NSProcessInfo.processInfo.systemUptime < end) { @autoreleasepool {
        NSMutableArray *all = [NSMutableArray array];
        for (NSDictionary *w in (__bridge_transfer NSArray *)CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID)) {
            if (![w[(id)kCGWindowOwnerName] isEqual:@(v[2])] || [w[(id)kCGWindowLayer] intValue] != 0) continue;
            CGRect r; CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(id)kCGWindowBounds], &r); NSString *t = w[(id)kCGWindowName] ?: @"?"; [all addObject:[NSString stringWithFormat:@"%@ (%.0f wide)", [t substringToIndex:MIN(12, t.length)], r.size.width]]; }
        [[NSRunLoop currentRunLoop] runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.001]];
        NSString *now = [NSString stringWithFormat:@"%@ | in front: %@", all.count ? [all componentsJoinedByString:@" over "] : @"none", NSWorkspace.sharedWorkspace.frontmostApplication.localizedName];
        if (![now isEqual:last]) { printf("      %6.0f ms: %s\n", (NSProcessInfo.processInfo.systemUptime - from) * 1000, now.UTF8String); fflush(stdout); last = now; }
        usleep(8000); } }
} return 0; }
