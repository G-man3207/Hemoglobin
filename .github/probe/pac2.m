#import <Foundation/Foundation.h>
#import <CFNetwork/CFNetwork.h>
static CFArrayRef got; static bool said;
static void done(void *c, CFArrayRef all, CFErrorRef e) { got = all ? CFRetain(all) : NULL; said = true; if (e) printf("      (%s)\n", [[(__bridge NSError *)e localizedDescription] UTF8String]); }
static void ask(NSString *script, NSString *to, double most) {
  double t = CFAbsoluteTimeGetCurrent(); CFStreamClientContext c = {0}; got = NULL; said = false;
  CFRunLoopSourceRef s = CFNetworkExecuteProxyAutoConfigurationURL((__bridge CFURLRef)[NSURL URLWithString:script], (__bridge CFURLRef)[NSURL URLWithString:to], done, &c);
  NSRunLoop *l = [NSRunLoop currentRunLoop]; CFRunLoopAddSource(CFRunLoopGetCurrent(), s, kCFRunLoopDefaultMode);
  while (!said && CFAbsoluteTimeGetCurrent() < t + most) [l runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:t + most - CFAbsoluteTimeGetCurrent()]];
  CFRunLoopSourceInvalidate(s); CFRelease(s);
  printf("  %-36s %-28s %s, %.0f ms\n", script.UTF8String, to.UTF8String, got ? [[(__bridge NSArray *)got valueForKey:(__bridge NSString *)kCFProxyTypeKey] componentsJoinedByString:@","].UTF8String : said ? "it can't" : "NOTHING", (CFAbsoluteTimeGetCurrent() - t) * 1000);
}
int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0);
  for (NSString *script in @[@"http://wpad/wpad.dat", @"http://no-such-name.example/a.pac", @"http://127.0.0.1:1/a.pac", @"http://10.255.255.1/a.pac", @"http://127.0.0.1:8811/nothing.pac"]) for (int k = 0; k < 4; k++) ask(script, [NSString stringWithFormat:@"https://server%d.example/", k], 40);
  NSString *good = @"http://127.0.0.1:8811/a.pac"; ask(good, @"https://a.example/", 10); ask(good, @"https://loops.example/", 10); for (int k = 0; k < 5; k++) { ask(good, [NSString stringWithFormat:@"https://after%d.example/", k], 10); if (k > 1) sleep(10); }
  NSDictionary *set = @{@"ProxyAutoConfigEnable": @1, @"ProxyAutoConfigURLString": good, @"ExceptionsList": @[@"*.near.example", @"169.254/16"], @"ExcludeSimpleHostnames": @1};
  for (NSString *to in @[@"https://a.example/", @"https://x.near.example/", @"http://intranet/", @"http://127.0.0.1:8080/", @"http://localhost/"]) {
    CFArrayRef a = CFNetworkCopyProxiesForURL((__bridge CFURLRef)[NSURL URLWithString:to], (__bridge CFDictionaryRef)set);
    printf("  with exceptions, %-28s %s\n", to.UTF8String, [[(__bridge NSArray *)a valueForKey:(__bridge NSString *)kCFProxyTypeKey] componentsJoinedByString:@","].UTF8String);
  }
} return 0; }
