#import <Foundation/Foundation.h>
#import <CFNetwork/CFNetwork.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>
static void images(const char *when) { int js = 0; for (uint32_t i = 0; i < _dyld_image_count(); i++) if (strstr(_dyld_get_image_name(i), "JavaScriptCore")) js = 1;
  task_vm_info_data_t t; mach_msg_type_number_t n = TASK_VM_INFO_COUNT; task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&t, &n);
  printf("  %s: %u libraries, JavaScriptCore %s, %.1f MB\n", when, _dyld_image_count(), js ? "IS IN OUR PROCESS" : "isn't here", t.phys_footprint / 1048576.0); }
static CFArrayRef got; static CFErrorRef wrong;
static void done(void *c, CFArrayRef all, CFErrorRef e) { got = all ? CFRetain(all) : NULL; wrong = e ? (CFErrorRef)CFRetain(e) : NULL; CFRunLoopStop(CFRunLoopGetCurrent()); }
int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0);
  images("at the start");
  NSURL *script = [NSURL URLWithString:@(argv[1])];
  for (NSString *to in @[@"https://www.example.com/", @"http://intra.example/", @"https://slow.example/", @"https://10.1.2.3/"]) {
    double t = CFAbsoluteTimeGetCurrent();
    CFStreamClientContext c = {0}; got = NULL; wrong = NULL;
    CFRunLoopSourceRef s = CFNetworkExecuteProxyAutoConfigurationURL((__bridge CFURLRef)script, (__bridge CFURLRef)[NSURL URLWithString:to], done, &c);
    CFStringRef mode = CFSTR("hemo.pac"); CFRunLoopAddSource(CFRunLoopGetCurrent(), s, mode); CFRunLoopRunInMode(mode, 10, false); CFRunLoopRemoveSource(CFRunLoopGetCurrent(), s, mode);
    printf("  %s -> %s %s, %.0f ms\n", to.UTF8String, [[(__bridge NSArray *)got valueForKey:(__bridge NSString *)kCFProxyTypeKey] componentsJoinedByString:@","].UTF8String, got ? [[NSString stringWithFormat:@"%@", [(__bridge NSArray *)got valueForKey:(__bridge NSString *)kCFProxyHostNameKey]] stringByReplacingOccurrencesOfString:@"\n" withString:@""].UTF8String : wrong ? [(__bridge NSError *)wrong description].UTF8String : "nothing", (CFAbsoluteTimeGetCurrent() - t) * 1000);
  }
  images("after CFNetworkExecuteProxyAutoConfigurationURL");
  double t = CFAbsoluteTimeGetCurrent(); CFErrorRef e = NULL;
  CFArrayRef a = CFNetworkCopyProxiesForAutoConfigurationScript((__bridge CFStringRef)@"function FindProxyForURL(url, host) { return 'PROXY a.example:8080; DIRECT' }", (__bridge CFURLRef)[NSURL URLWithString:@"https://www.example.com/"], &e);
  printf("  the text of one: %s, %.0f ms\n", a ? [[(__bridge NSArray *)a description] stringByReplacingOccurrencesOfString:@"\n" withString:@""].UTF8String : "nothing", (CFAbsoluteTimeGetCurrent() - t) * 1000);
  images("after CFNetworkCopyProxiesForAutoConfigurationScript");
  t = CFAbsoluteTimeGetCurrent(); e = NULL; a = CFNetworkCopyProxiesForAutoConfigurationScript((__bridge CFStringRef)@"function FindProxyForURL(url, host) { for (;;); }", (__bridge CFURLRef)[NSURL URLWithString:@"https://www.example.com/"], &e);
  printf("  one without an end: %s, %.0f ms\n", a ? "something" : e ? [(__bridge NSError *)e description].UTF8String : "nothing", (CFAbsoluteTimeGetCurrent() - t) * 1000);
} return 0; }
