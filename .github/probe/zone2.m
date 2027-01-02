#import <Cocoa/Cocoa.h>
int main(int c, char **v) { @autoreleasepool { [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory]; if (c > 1) [NSTimeZone localTimeZone]; const char *who = c > 1 ? "asked before" : "never asked"; double begun = CFAbsoluteTimeGetCurrent();
  printf("  NSSystemTimeZoneDidChangeNotification is \"%s\"\n", NSSystemTimeZoneDidChangeNotification.UTF8String);
  NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(50, 50, 200, 100) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; [w makeKeyAndOrderFront:nil];
  [[NSNotificationCenter defaultCenter] addObserverForName:NSSystemTimeZoneDidChangeNotification object:nil queue:nil usingBlock:^(NSNotification *x) { char at[300] = ""; ssize_t l = readlink("/etc/localtime", at, 299); if (l > 0) at[l] = 0; printf("  %s: after %.2f s, %s\n", who, CFAbsoluteTimeGetCurrent() - begun, at); }];
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 13 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ printf("  %s: over\n", who); exit(0); }); [NSApp run]; } }
