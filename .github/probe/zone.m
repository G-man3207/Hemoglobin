#import <Cocoa/Cocoa.h>
#import <notify.h>
#import <notify_keys.h>
static double begun;
static void say(NSString *what) { char at[300] = ""; ssize_t l = readlink("/etc/localtime", at, 299); if (l > 0) at[l] = 0; printf("  after %.2f s: %s; %s, [NSTimeZone systemTimeZone] %s\n", CFAbsoluteTimeGetCurrent() - begun, what.UTF8String, at, [NSTimeZone systemTimeZone].name.UTF8String); fflush(stdout); }
int main(int c, char **v) { @autoreleasepool { [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular]; begun = CFAbsoluteTimeGetCurrent(); [NSTimeZone localTimeZone];
  for (NSString *n in @[@"NSSystemTimeZoneDidChangeNotification", @"kCFTimeZoneSystemTimeZoneDidChangeNotification", @"NSSystemClockDidChangeNotification"]) [[NSNotificationCenter defaultCenter] addObserverForName:n object:nil queue:nil usingBlock:^(NSNotification *x) { say([@"own: " stringByAppendingString:x.name]); }];
  for (int i = 1; i < c; i++) [[NSDistributedNotificationCenter defaultCenter] addObserverForName:@(v[i]) object:nil queue:nil usingBlock:^(NSNotification *x) { say([@"to all: " stringByAppendingString:x.name]); }];
  int t; for (NSString *n in @[@kNotifyTimeZoneChange, @kNotifyClockSet, @"com.apple.system.timezone.auto", @"com.apple.tzlink.notification.timezone.updated"]) notify_register_dispatch(n.UTF8String, &t, dispatch_get_main_queue(), ^(int x) { say([@"notify: " stringByAppendingString:n]); });
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 14 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ printf("  over\n"); exit(0); }); [NSApp run]; } }
