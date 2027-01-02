#import <Cocoa/Cocoa.h>
static void say(NSString *s) { FILE *f = fopen("/tmp/comeback.txt", "a"); fprintf(f, "      it heard: %s\n", s.UTF8String); fclose(f); }
static NSString *event(void) { NSAppleEventDescriptor *e = NSAppleEventManager.sharedAppleEventManager.currentAppleEvent; if (!e) return @"no event"; NSMutableString *s = [NSMutableString stringWithFormat:@"%@", e]; for (NSString *k in @[@"why?", @"prdt", @"lgit", @"svit", @"rflg"]) { AEKeyword w = 0; const char *c = k.UTF8String; for (int i = 0; i < 4; i++) w = w << 8 | (unsigned char)c[i]; NSAppleEventDescriptor *a = [e attributeDescriptorForKeyword:w] ?: [e paramDescriptorForKeyword:w]; if (a) [s appendFormat:@" %@=%@", k, a]; } return [s stringByReplacingOccurrencesOfString:@"\n" withString:@" "]; }
@interface D : NSObject <NSApplicationDelegate> @property (strong) NSWindow *w; @end
@implementation D
- (void)applicationWillFinishLaunching:(NSNotification *)n { say(@"will finish launching"); }
- (void)applicationDidFinishLaunching:(NSNotification *)n { say([NSString stringWithFormat:@"did finish launching, user info %@, event %@", [n.userInfo.description stringByReplacingOccurrencesOfString:@"\n" withString:@" "], event()]);
  self.w = [[NSWindow alloc] initWithContentRect:NSMakeRect(200, 200, 300, 200) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable backing:NSBackingStoreBuffered defer:NO]; self.w.restorable = NO; self.w.title = @"comeback"; [self.w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; [NSApp invalidateRestorableState]; }
- (BOOL)applicationSupportsSecureRestorableState:(NSApplication *)a { return YES; }
- (void)application:(NSApplication *)a willEncodeRestorableState:(NSCoder *)c { [c encodeObject:@"tabs" forKey:@"what"]; say(@"is asked what to keep"); }
- (void)application:(NSApplication *)a didDecodeRestorableState:(NSCoder *)c { say([NSString stringWithFormat:@"IS TOLD TO COME BACK with %@", [c decodeObjectOfClass:NSString.class forKey:@"what"]]); }
- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)a { say([NSString stringWithFormat:@"should end, event %@", event()]); return NSTerminateNow; }
- (void)applicationWillTerminate:(NSNotification *)n { say(@"ends"); }
@end
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; static D *d; d = [D new]; NSApp.delegate = d; NSApp.activationPolicy = NSApplicationActivationPolicyRegular; [NSWorkspace.sharedWorkspace.notificationCenter addObserverForName:NSWorkspaceWillPowerOffNotification object:nil queue:nil usingBlock:^(NSNotification *n) { say(@"the power goes off, or the user logs out"); }]; [NSApp run]; } }
