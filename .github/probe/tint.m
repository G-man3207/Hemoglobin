#import <Cocoa/Cocoa.h>
extern int sandbox_init(const char *, uint64_t, char **);
static void lock(void) { NSString *r = [NSString stringWithContentsOfFile:@"/tmp/lock.sb" encoding:4 error:nil]; r = [[r stringByReplacingOccurrencesOfString:@"HOME" withString:NSHomeDirectory()] stringByReplacingOccurrencesOfString:@"\"APP\"" withString:@"\"/tmp\""]; char *why = NULL; int c = sandbox_init(r.UTF8String, 0, &why); if (c) printf("    not locked: %s\n", why); }
static NSString *hex(NSColor *c) { c = [c colorUsingColorSpace:NSColorSpace.sRGBColorSpace]; return [NSString stringWithFormat:@"#%02x%02x%02x", (int)round(c.redComponent * 255), (int)round(c.greenComponent * 255), (int)round(c.blueComponent * 255)]; }
static void say(const char *when) {
    printf("  %s: as it is %s, accent %s", when, hex(NSColor.selectedTextBackgroundColor).UTF8String, hex(NSColor.controlAccentColor).UTF8String);
    for (NSAppearanceName n in @[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]) { __block NSString *a, *b; NSAppearance *was = NSAppearance.currentAppearance;
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
        NSAppearance.currentAppearance = [NSAppearance appearanceNamed:n]; a = hex(NSColor.selectedTextBackgroundColor); NSAppearance.currentAppearance = was;
        [[NSAppearance appearanceNamed:n] performAsCurrentDrawingAppearance:^{ b = hex(NSColor.selectedTextBackgroundColor); }]; printf(", %s %s %s", n.UTF8String + 16, a.UTF8String, b.UTF8String); }
    NSUserDefaults *d = NSUserDefaults.standardUserDefaults; printf("; defaults: %s, %s\n", [[d objectForKey:@"AppleHighlightColor"] description].UTF8String, [[d objectForKey:@"AppleAccentColor"] description].UTF8String);
}
int main(int c, char **v) { @autoreleasepool {
    printf("--- "); for (int i = 1; i < c; i++) printf("%s ", v[i]); printf("\n");
    for (int i = 1; i < c; i++) { if (!strcmp(v[i], "lock") || !strcmp(v[i], "late")) lock(); if (!strcmp(v[i], "app")) { [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; } if (!strcmp(v[i], "say")) say("so far"); if (!strcmp(v[i], "run")) { [NSApp finishLaunching]; [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:1.5]]; } }
    say("in the end"); } }
