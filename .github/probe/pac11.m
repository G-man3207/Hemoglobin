#import <Foundation/Foundation.h>
#import <CFNetwork/CFNetwork.h>
static NSString *all; static BOOL said;
static void done(void *c, CFArrayRef list, CFErrorRef e) {
    NSMutableArray *out = [NSMutableArray array];
    for (NSDictionary *p in (__bridge NSArray *)list) { NSMutableArray *one = [NSMutableArray array]; for (NSString *k in [p.allKeys sortedArrayUsingSelector:@selector(compare:)]) [one addObject:[NSString stringWithFormat:@"%@ %@", [k stringByReplacingOccurrencesOfString:@"kCFProxy" withString:@""], p[k]]]; [out addObject:[one componentsJoinedByString:@", "]]; }
    all = e ? [NSString stringWithFormat:@"error %@", ((__bridge NSError *)e).localizedDescription] : [out componentsJoinedByString:@" THEN "]; said = YES;
}
static NSString *script(NSString *says) { return [NSString stringWithFormat:@"function FindProxyForURL(url, host) { return '%@' }", says]; }
static void wait_for(double s) { NSDate *end = [NSDate dateWithTimeIntervalSinceNow:s]; while (!said && end.timeIntervalSinceNow > 0) [NSRunLoop.currentRunLoop runMode:NSDefaultRunLoopMode beforeDate:[NSDate dateWithTimeIntervalSinceNow:0.05]]; }
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (argc < 2) for (NSString *says in @[@"DIRECT", @"PROXY p.example:8080", @"PROXY p.example", @"HTTP p.example:8080", @"HTTPS p.example:8443", @"HTTPS p.example", @"SOCKS p.example:1080", @"SOCKS5 p.example:1080", @"SOCKS4 p.example:1080", @"HTTPS a.example:8443; PROXY b.example:8080; DIRECT", @"PROXY https://p.example:8443", @"QUIC p.example:443"])
        for (NSString *to in @[@"http://site.example/", @"https://site.example/"]) {
            CFStreamClientContext c = {0}; all = @"NOTHING"; said = NO;
            CFRunLoopSourceRef s = CFNetworkExecuteProxyAutoConfigurationScript((__bridge CFStringRef)script(says), (__bridge CFURLRef)[NSURL URLWithString:to], done, &c);
            CFRunLoopAddSource(CFRunLoopGetCurrent(), s, kCFRunLoopDefaultMode); wait_for(8); CFRunLoopSourceInvalidate(s); CFRelease(s);
            printf("  \"%s\" for %s: %s\n", says.UTF8String, to.UTF8String, all.UTF8String); }
    else { NSString *port = @(argv[1]), *at = [@"localhost:" stringByAppendingString:port]; NSNumber *n = @(port.intValue);
        NSArray *ways = @[@[@"PAC PROXY", @{@"ProxyAutoConfigEnable": @1, @"ProxyAutoConfigJavaScript": script([@"PROXY " stringByAppendingString:at])}], @[@"PAC HTTPS", @{@"ProxyAutoConfigEnable": @1, @"ProxyAutoConfigJavaScript": script([@"HTTPS " stringByAppendingString:at])}],
            @[@"the field for web proxies (HTTP)", @{@"HTTPEnable": @1, @"HTTPProxy": @"localhost", @"HTTPPort": n}], @[@"the field for secure web proxies (HTTPS)", @{@"HTTPSEnable": @1, @"HTTPSProxy": @"localhost", @"HTTPSPort": n}]];
        for (NSArray *way in ways) for (NSString *to in @[@"http://site.example/", @"https://site.example/"]) {
            NSURLSessionConfiguration *c = NSURLSessionConfiguration.ephemeralSessionConfiguration; c.connectionProxyDictionary = way[1]; c.timeoutIntervalForRequest = 3; said = NO;
            printf("  NSURLSession, %s, %s\n", [way[0] UTF8String], to.UTF8String);
            [[[NSURLSession sessionWithConfiguration:c] dataTaskWithURL:[NSURL URLWithString:to] completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) { all = e ? [NSString stringWithFormat:@"%ld %@", (long)e.code, e.localizedDescription] : [NSString stringWithFormat:@"status %ld", (long)((NSHTTPURLResponse *)r).statusCode]; dispatch_async(dispatch_get_main_queue(), ^{ said = YES; }); }] resume];
            wait_for(6); usleep(300000); printf("      it ends with: %s\n", said ? all.UTF8String : "nothing in 6 s"); } }
} return 0; }
