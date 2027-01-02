#import <Cocoa/Cocoa.h>
static void say(NSString *s) { printf("      %.3f %s\n", fmod(NSProcessInfo.processInfo.systemUptime, 1000), s.UTF8String); fflush(stdout); }
@interface V : NSView @property NSString *name; @end
@implementation V
- (BOOL)isFlipped { return NO; } - (BOOL)acceptsFirstResponder { return YES; } - (BOOL)mouseDownCanMoveWindow { return NO; }
- (NSString *)at:(NSEvent *)e { return [NSString stringWithFormat:@"%@, event %ld, clicks %ld, key %d, app active %d", self.name, (long)e.eventNumber, (long)(e.type == 8 || e.type == 9 || e.type == 5 ? 0 : e.clickCount), self.window.isKeyWindow, NSApp.isActive]; }
- (BOOL)acceptsFirstMouse:(NSEvent *)e { say([@"acceptsFirstMouse: " stringByAppendingString:e ? [self at:e] : @"nothing"]); return YES; }
- (void)mouseDown:(NSEvent *)e { say([@"mouseDown " stringByAppendingString:[self at:e]]); }
- (void)mouseUp:(NSEvent *)e { say([@"mouseUp " stringByAppendingString:[self at:e]]); }
- (void)rightMouseDown:(NSEvent *)e { say([@"rightMouseDown " stringByAppendingString:[self at:e]]); }
- (void)mouseEntered:(NSEvent *)e { say([@"mouseEntered " stringByAppendingString:self.name]); }
- (void)mouseExited:(NSEvent *)e { say([@"mouseExited " stringByAppendingString:self.name]); }
- (void)mouseMoved:(NSEvent *)e { static int n = 0; if (n++ % 4 == 0) say([@"mouseMoved " stringByAppendingString:self.name]); }
@end
@interface D : NSObject <NSApplicationDelegate, NSWindowDelegate> @end
@implementation D
- (void)windowDidBecomeKey:(NSNotification *)n { say([NSString stringWithFormat:@"%@ has the keyboard", [n.object title]]); }
- (void)windowDidResignKey:(NSNotification *)n { say([NSString stringWithFormat:@"%@ no longer has it", [n.object title]]); }
- (void)applicationDidBecomeActive:(NSNotification *)n { say(@"the program is in front"); }
- (void)applicationDidResignActive:(NSNotification *)n { say(@"the program is behind"); }
@end
int main(int c, char **v) { @autoreleasepool {
  [NSApplication sharedApplication]; NSApp.activationPolicy = NSApplicationActivationPolicyRegular; D *d = [D new]; NSApp.delegate = d; BOOL always = c > 1 && !strcmp(v[1], "always"); NSMutableArray *all = [NSMutableArray new];
  for (int i = 0; i < 2; i++) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(20 + 480 * i, 300, 460, 400) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskFullSizeContentView backing:NSBackingStoreBuffered defer:NO];
    w.title = i ? @"two" : @"one"; w.titlebarAppearsTransparent = YES; w.titleVisibility = NSWindowTitleHidden; w.toolbar = [[NSToolbar alloc] initWithIdentifier:@"x"]; w.toolbarStyle = NSWindowToolbarStyleUnifiedCompact; w.delegate = d; w.releasedWhenClosed = NO;
    V *x = [[V alloc] initWithFrame:NSMakeRect(0, 0, 460, 400)]; x.name = w.title; [x addTrackingArea:[[NSTrackingArea alloc] initWithRect:x.bounds options:NSTrackingMouseEnteredAndExited | NSTrackingMouseMoved | NSTrackingInVisibleRect | (always ? NSTrackingActiveAlways : NSTrackingActiveInKeyWindow) owner:x userInfo:nil]];
    w.contentView = x; [w makeKeyAndOrderFront:nil]; [all addObject:w];
    NSRect f = w.frame; printf("    %s: %.0f %.0f %.0fx%.0f\n", w.title.UTF8String, f.origin.x, NSScreen.screens[0].frame.size.height - NSMaxY(f), f.size.width, f.size.height);
  }
  [NSEvent addLocalMonitorForEventsMatchingMask:NSEventMaskLeftMouseDown | NSEventMaskLeftMouseUp handler:^NSEvent *(NSEvent *e) { say([NSString stringWithFormat:@"the watcher: %s, event %ld, window %@, key %d, app active %d, y %.0f", e.type == 1 ? "down" : "up", (long)e.eventNumber, e.window.title, e.window.isKeyWindow, NSApp.isActive, e.locationInWindow.y]); return e; }];
  [NSApp activateIgnoringOtherApps:YES]; [NSApp run];
} }
