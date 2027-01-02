#import <AppKit/AppKit.h>
#include <time.h>
extern int sandbox_init(const char *profile, uint64_t flags, char **why);
static double from; static double ms(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e6 - from; }
static void lock(const char *path) { NSString *s = [NSString stringWithContentsOfFile:@(path) encoding:NSUTF8StringEncoding error:nil]; char *why = 0; int r = sandbox_init(s.UTF8String, 0, &why); printf("  locked: %d %s\n", r, why ?: ""); }
@interface Servant : NSResponder <NSApplicationDelegate, NSServicesMenuRequestor> @property (copy) NSString *text, *back; @end
@implementation Servant
- (id)validRequestorForSendType:(NSPasteboardType)s returnType:(NSPasteboardType)r { BOOL a = !s || [s isEqual:NSPasteboardTypeString] || [s isEqual:@"NSStringPboardType"], b = !r || [r isEqual:NSPasteboardTypeString] || [r isEqual:@"NSStringPboardType"]; return a && b && (s || r) ? self : nil; }
- (BOOL)writeSelectionToPasteboard:(NSPasteboard *)p types:(NSArray *)t { printf("  %.0f ms: it asks for the text\n", ms()); fflush(stdout); [p clearContents]; return [p setString:self.text forType:NSPasteboardTypeString]; }
- (BOOL)readSelectionFromPasteboard:(NSPasteboard *)p { self.back = [p stringForType:NSPasteboardTypeString]; return YES; }
@end
int main(int argc, char **argv) { @autoreleasepool {
  from = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e6; NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyAccessory]; Servant *me = [Servant new]; app.delegate = me;
  if (!strcmp(argv[1], "perform")) { if (argc > 4) lock(argv[4]); NSPasteboard *p = [NSPasteboard pasteboardWithUniqueName]; [p declareTypes:@[NSPasteboardTypeString] owner:nil]; [p setString:@(argv[3]) forType:NSPasteboardTypeString]; BOOL ok = NSPerformService(@(argv[2]), p); printf("  %s: %d after %.0f ms, gives [%s]\n", argv[2], ok, ms(), [p stringForType:NSPasteboardTypeString].UTF8String); return 0; }
  me.text = @(argv[2]); if (argc > 5) lock(argv[5]); [app registerServicesMenuSendTypes:@[NSPasteboardTypeString] returnTypes:@[NSPasteboardTypeString]]; [app finishLaunching]; NSMenu *menu = [NSMenu new]; app.servicesMenu = menu; printf("  %.0f ms: shows the menu\n", ms()); fflush(stdout);
  double h = NSScreen.screens[0].frame.size.height; BOOL picked = [menu popUpMenuPositioningItem:nil atLocation:NSMakePoint(atof(argv[3]), h - atof(argv[4])) inView:nil]; [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:3]];
  printf("  %.0f ms: picked %d of %ld, gives [%s]\n", ms(), picked, (long)menu.numberOfItems, me.back.UTF8String ?: "nothing"); return 0;
} }
