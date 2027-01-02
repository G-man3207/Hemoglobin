#import <Carbon/Carbon.h>
#import <Cocoa/Cocoa.h>
static id get(AXUIElementRef x, NSString *n) { CFTypeRef o = NULL; if (!x) return nil; AXUIElementCopyAttributeValue(x, (__bridge CFStringRef)n, &o); return CFBridgingRelease(o); }
static NSString *name, *app, *page;
static int number = 0;
static AXUIElementRef browser(void) {
  static AXUIElementRef last = NULL; static pid_t pid = 0;
  if (last && kill(pid, 0) == 0 && [get(last, @"AXWindows") count]) return last;
  for (NSRunningApplication *r in NSWorkspace.sharedWorkspace.runningApplications) if ([r.localizedName isEqual:name] || [r.executableURL.lastPathComponent isEqual:name]) { AXUIElementRef x = AXUIElementCreateApplication(r.processIdentifier); if ([get(x, @"AXWindows") count]) { last = x; pid = r.processIdentifier; return x; } CFRelease(x); }
  return NULL; }
static NSString *title(void) { AXUIElementRef b = browser(); id w = get(b, @"AXFocusedWindow") ?: [get(b, @"AXWindows") firstObject]; return w ? (get((__bridge AXUIElementRef)w, @"AXTitle") ?: @"") : @"no window"; }
static NSUInteger windows(void) { return [get(browser(), @"AXWindows") count]; }
static void rest(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
static void press(int code, CGEventFlags flags) { for (int down = 1; down >= 0; down--) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, code, down); CGEventSetFlags(e, flags); CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(12000); } }
static NSString *sign(int code, CGEventFlags flags) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, code, true); CGEventSetFlags(e, flags & kCGEventFlagMaskShift); NSString *s = [NSEvent eventWithCGEvent:e].characters; CFRelease(e); return s ?: @""; }
static NSArray *parts(NSString *t) { return [t hasPrefix:@"L¦"] ? [[t componentsSeparatedByString:@"¦end"][0] componentsSeparatedByString:@"¦"] : nil; }
static BOOL begin(BOOL new) {
  for (int tries = 0; tries < 3; tries++) {
    if (new || tries) { number++; NSTask *t = [NSTask launchedTaskWithLaunchPath:@"/usr/bin/open" arguments:@[@"-a", app, [NSString stringWithFormat:@"%@?n=%d", page, number]]]; [t waitUntilExit]; for (int i = 0; i < 40 && ![parts(title())[1] isEqual:@(number).stringValue]; i++) rest(0.1); rest(0.3); }
    press(125, 0);
    for (int i = 0; i < 12; i++) { rest(0.05); NSArray *p = parts(title()); if (p.count > 5 && [p[2] isEqual:@"1"] && [p[4] isEqual:@""] && [p[5] isEqual:@""]) return YES; }
  }
  return NO; }
static int failed = 0;
static void home(void) { NSArray *all = CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)@{(__bridge id)kTISPropertyInputSourceID: @"com.apple.keylayout.ABC"}, true)); if (all.count) TISSelectInputSource((__bridge TISInputSourceRef)all[0]); rest(0.3); }
int main(int c, char **v) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0); name = @(v[1]); app = @(v[2]); page = @(v[3]);
  if (!CGPreflightPostEventAccess() || !AXIsProcessTrusted()) printf("  may press keys: %d, may look: %d\n", CGPreflightPostEventAccess(), AXIsProcessTrusted());
  int plain[] = {17, 15, 37, 3, 33, 30, 41, 39, 24, 27, 44, 42, 10, 18, 19, 43, 47}, high[] = {33, 30, 41, 39, 24, 27, 44, 18}; BOOL new = YES;
  for (int l = 4; l < c; l++) {
    NSArray *all = CFBridgingRelease(TISCreateInputSourceList((__bridge CFDictionaryRef)@{(__bridge id)kTISPropertyInputSourceID: @(v[l])}, true)); NSString *short_name = [@(v[l]) componentsSeparatedByString:@"."].lastObject;
    if (!all.count) { printf("%s: no such keyboard\n", v[l]); continue; }
    TISEnableInputSource((__bridge TISInputSourceRef)all[0]); TISSelectInputSource((__bridge TISInputSourceRef)all[0]); rest(0.5);
    for (int k = 0; k < 25; k++) {
      int code = k < 17 ? plain[k] : high[k - 17]; CGEventFlags flags = kCGEventFlagMaskCommand | (k < 17 ? 0 : kCGEventFlagMaskShift);
      NSMutableArray *did = [NSMutableArray new];
      if (!begin(new)) {
        id f = get(browser(), @"AXFocusedUIElement"); AXUIElementRef x = (__bridge AXUIElementRef)f;
        printf("%s %d: the page doesn't come, its window says \"%s\"; in front is %s, and the keyboard in %s \"%s\"\n", short_name.UTF8String, code, title().UTF8String, NSWorkspace.sharedWorkspace.frontmostApplication.localizedName.UTF8String, f ? [get(x, @"AXRole") UTF8String] : "nothing", f ? [[get(x, @"AXDescription") description] UTF8String] : "");
        new = YES; press(53, 0); rest(0.3); press(53, 0); if (++failed > 2) { NSTask *t = [NSTask launchedTaskWithLaunchPath:@"/usr/sbin/screencapture" arguments:@[@"-x", [NSString stringWithFormat:@"out/stuck-%@-%@-%d.png", [app lastPathComponent], short_name, code]]]; [t waitUntilExit]; home(); return 3; } continue; }
      new = NO; NSArray *a = parts(title()); NSUInteger had = windows();
      press(code, flags);
      NSString *t = title(); for (int i = 0; i < 14; i++) { rest(0.05); NSString *now = title(); if (![now isEqual:t]) { t = now; if (i < 9) i = 9; } }
      NSArray *b = parts(t); NSUInteger has = windows();
      if (has != had) [did addObject:[NSString stringWithFormat:@"%+ld window", (long)has - (long)had]];
      if (!b) [did addObject:[NSString stringWithFormat:@"goes to \"%@\"", [t substringToIndex:MIN(t.length, 34)]]];
      else {
        if (![b[1] isEqual:a[1]]) [did addObject:@"goes to another tab"];
        else {
          if (![b[2] isEqual:a[2]]) [did addObject:[b[2] intValue] < [a[2] intValue] ? @"back" : @"forward"];
          if (![b[3] isEqual:a[3]]) [did addObject:[b[3] doubleValue] > [a[3] doubleValue] ? @"larger" : @"smaller"];
          if ([b[4] length]) { id f = get(browser(), @"AXFocusedUIElement"); NSString *s = f ? (get((__bridge AXUIElementRef)f, @"AXDescription") ?: get((__bridge AXUIElementRef)f, @"AXTitle") ?: get((__bridge AXUIElementRef)f, @"AXRole")) : @"nobody"; [did addObject:[NSString stringWithFormat:@"the keyboard goes to %@", [s length] ? s : @"something"]]; }
          if ([b[5] length]) [did addObject:[NSString stringWithFormat:@"the page hears %@", b[5]]]; } }
      printf("%s %d %s '%s': %s\n", short_name.UTF8String, code, k < 17 ? "cmd" : "cmd-shift", sign(code, flags).UTF8String, did.count ? [[did componentsJoinedByString:@", "] UTF8String] : "nothing");
      if (has != had || !b || ![b[1] isEqual:a[1]] || [b[4] length]) { press(53, 0); rest(0.25); press(53, 0); rest(0.25); new = !parts(title()) || [parts(title())[4] length]; }
    }
  }
  home();
} }
