#import <Cocoa/Cocoa.h>
static int all, other, wrong; static NSMutableDictionary *by;
@interface V : NSView @end
@implementation V
- (BOOL)acceptsFirstResponder { return YES; } - (BOOL)acceptsFirstMouse:(NSEvent *)e { return YES; } - (BOOL)mouseDownCanMoveWindow { return NO; }
- (void)updateTrackingAreas { [super updateTrackingAreas]; for (NSTrackingArea *t in self.trackingAreas) [self removeTrackingArea:t]; [self addTrackingArea:[[NSTrackingArea alloc] initWithRect:NSZeroRect options:NSTrackingMouseMoved | NSTrackingMouseEnteredAndExited | NSTrackingActiveAlways | NSTrackingInVisibleRect owner:self userInfo:nil]]; }
- (void)hear:(NSEvent *)e { NSWindow *own = self.window, *w = e.window; NSPoint at = e.locationInWindow, p = w == own ? at : [own convertPointFromScreen:w ? [w convertPointToScreen:at] : at]; CGPoint g = e.CGEvent ? CGEventGetLocation(e.CGEvent) : CGPointZero; double high = NSScreen.screens[0].frame.size.height;
  NSPoint q = [own convertPointFromScreen:NSMakePoint(g.x, high - g.y)]; double H = own.contentView.frame.size.height; all++; if (w != own) other++; NSString *k = [NSString stringWithFormat:@"%lu by %@", (unsigned long)e.type, w == own ? @"ours" : w ? NSStringFromClass(w.class) : @"none"]; by[k] = @([by[k] intValue] + 1);
  if (fabs(p.y - q.y) > 3 || fabs(p.x - q.x) > 3) { wrong++; printf("  type %lu, clicks %ld, by %s: spot_in says %.0f %.0f from the top, the event itself %.0f %.0f; its window %.0f,%.0f %.0fx%.0f, ours %.0f,%.0f %.0fx%.0f, the mouse now %.0f %.0f, %.0f ms old\n", (unsigned long)e.type, e.type < 5 ? (long)e.clickCount : 0, w ? NSStringFromClass(w.class).UTF8String : "none", p.x, H - p.y, q.x, H - q.y, w.frame.origin.x, w.frame.origin.y, w.frame.size.width, w.frame.size.height, own.frame.origin.x, own.frame.origin.y, own.frame.size.width, own.frame.size.height, NSEvent.mouseLocation.x, high - NSEvent.mouseLocation.y, (NSProcessInfo.processInfo.systemUptime - e.timestamp) * 1000); } }
- (void)mouseDown:(NSEvent *)e { [self hear:e]; } - (void)mouseUp:(NSEvent *)e { [self hear:e]; } - (void)mouseDragged:(NSEvent *)e { [self hear:e]; } - (void)mouseMoved:(NSEvent *)e { [self hear:e]; } - (void)mouseEntered:(NSEvent *)e { [self hear:e]; } - (void)mouseExited:(NSEvent *)e { [self hear:e]; }
@end
@interface D : NSObject <NSApplicationDelegate> @property NSWindow *w; @end
@implementation D
- (void)applicationDidFinishLaunching:(NSNotification *)n { NSWindow *w = self.w = [[NSWindow alloc] initWithContentRect:NSMakeRect(60, 100, 800, 560) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskFullSizeContentView backing:NSBackingStoreBuffered defer:NO];
  w.titleVisibility = NSWindowTitleHidden; w.titlebarAppearsTransparent = YES; w.titlebarSeparatorStyle = NSTitlebarSeparatorStyleNone; w.toolbar = [[NSToolbar alloc] initWithIdentifier:@"x"]; w.toolbarStyle = NSWindowToolbarStyleUnifiedCompact; w.tabbingMode = NSWindowTabbingModeDisallowed; w.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary;
  w.contentView = [V new]; w.acceptsMouseMovedEvents = YES; [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:w.contentView]; [NSApp activateIgnoringOtherApps:YES]; [w performSelector:@selector(toggleFullScreen:) withObject:nil afterDelay:1]; [NSTimer scheduledTimerWithTimeInterval:30 repeats:YES block:^(NSTimer *t) { [self sum]; }]; }
- (void)sum { printf("  -- %d events, %d by another window, %d wrong: %s\n", all, other, wrong, [[by description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String); }
- (void)applicationWillTerminate:(NSNotification *)n { [self sum]; }
@end
int main(void) { @autoreleasepool { setbuf(stdout, 0); by = [NSMutableDictionary new]; signal(SIGTERM, SIG_DFL); NSApplication *a = NSApplication.sharedApplication; a.activationPolicy = NSApplicationActivationPolicyRegular; D *d = [D new]; a.delegate = d; [a run]; } }
