#import <Cocoa/Cocoa.h>
#include <spawn.h>
#include <sys/wait.h>
extern char **environ;

static NSDictionary<NSNumber *, NSString *> *owners(void) {
    NSMutableDictionary *all = [NSMutableDictionary dictionary];
    NSArray *list = CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID));
    for (NSDictionary *w in list) {
        CGRect r;
        CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(id)kCGWindowBounds], &r);
        if ([w[(id)kCGWindowLayer] intValue] == 0 && r.size.width > 200 && r.size.height > 100 && [w[(id)kCGWindowAlpha] doubleValue] > 0) all[w[(id)kCGWindowOwnerPID]] = [NSString stringWithFormat:@"%@ at %.0f,%.0f %.0fx%.0f", w[(id)kCGWindowOwnerName] ?: @"?", r.origin.x, r.origin.y, r.size.width, r.size.height];
    }
    return all;
}

int main(int c, char **v) {
    @autoreleasepool {
        double limit = atof(v[1]);
        NSDictionary *before = owners();
        NSDate *t = [NSDate date];
        pid_t p;
        int said = -1, over = 0;
        if (posix_spawnp(&p, v[2], NULL, NULL, v + 2, environ)) { puts("the command did not start"); return 1; }
        while (-t.timeIntervalSinceNow < limit) {
            @autoreleasepool {
                if (!over && waitpid(p, &said, WNOHANG) == p) over = (int)(-t.timeIntervalSinceNow * 1000);
                NSDictionary *now = owners();
                for (NSNumber *o in now) if (!before[o]) { printf("%d ms %s (%d), the command ended after %d ms with %d\n", (int)(-t.timeIntervalSinceNow * 1000), [now[o] UTF8String], o.intValue, over, WEXITSTATUS(said)); return 0; }
            }
            usleep(15000);
        }
        printf("none in %.0f s, the command ended after %d ms with %d\n", limit, over, WEXITSTATUS(said));
    }
    return 2;
}
