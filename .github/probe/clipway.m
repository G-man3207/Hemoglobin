#import <Cocoa/Cocoa.h>
static NSString *way = @""; static volatile double since = 0; static volatile BOOL asked = NO; static BOOL done = NO; static NSMenuItem *thePaste, *theOwn; static NSMenu *edit;
static double now(void) { return CFAbsoluteTimeGetCurrent(); }
static void key(int code, CGEventFlags f) { for (int d = 1; d >= 0; d--) { CGEventRef e = CGEventCreateKeyboardEvent(NULL, code, d); CGEventSetFlags(e, f); CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(20000); } }
static void click(CGPoint p) { for (int t = 0; t < 3; t++) { CGEventRef e = CGEventCreateMouseEvent(NULL, (CGEventType[]){ kCGEventMouseMoved, kCGEventLeftMouseDown, kCGEventLeftMouseUp }[t], p, 0); CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(30000); } }
static void look(void) {
  asked = NO; since = now(); NSString *s = [NSPasteboard.generalPasteboard stringForType:NSPasteboardTypeString]; double t = (now() - since) * 1000; since = 0;
  printf("  %-58s %s (%4.0f ms, it got %s)\n", way.UTF8String, asked ? "ASKS   " : "is fine", t, s.UTF8String ?: "nothing"); fflush(stdout); done = YES;
}
static void later(double s, void (^what)(void)) { dispatch_after(dispatch_time(DISPATCH_TIME_NOW, s * NSEC_PER_SEC), dispatch_get_main_queue(), what); }
static NSEvent *made(void) { return [NSEvent keyEventWithType:NSEventTypeKeyDown location:NSZeroPoint modifierFlags:NSEventModifierFlagCommand timestamp:NSProcessInfo.processInfo.systemUptime windowNumber:NSApp.keyWindow.windowNumber context:nil characters:@"v" charactersIgnoringModifiers:@"v" isARepeat:NO keyCode:9]; }
@interface V : NSView @end
@implementation V
- (BOOL)acceptsFirstResponder { return YES; }
- (BOOL)performKeyEquivalent:(NSEvent *)e {
  if ([way hasPrefix:@"key: read at once"]) { look(); return YES; }
  if ([way hasPrefix:@"key: a made-up one for the menu bar"]) { [NSApp.mainMenu performKeyEquivalent:made()]; return YES; }
  if ([way hasPrefix:@"key: given to the menu at once"]) { [NSApp.mainMenu performKeyEquivalent:e]; return YES; }
  if ([way hasPrefix:@"key: given to the menu 40 ms later"]) { later(0.04, ^{ [NSApp.mainMenu performKeyEquivalent:e]; }); return YES; }
  if ([way hasPrefix:@"key: given to the menu 700 ms later"]) { later(0.7, ^{ [NSApp.mainMenu performKeyEquivalent:e]; }); return YES; }
  if ([way hasPrefix:@"key: sendAction"]) { [NSApp sendAction:@selector(paste:) to:nil from:self]; return YES; }
  if ([way hasPrefix:@"key: sendAction from the item"]) { [NSApp sendAction:@selector(paste:) to:nil from:thePaste]; return YES; }
  return [super performKeyEquivalent:e];
}
- (void)mouseDown:(NSEvent *)e {
  if ([way hasPrefix:@"click: a made-up key for the menu bar"]) [NSApp.mainMenu performKeyEquivalent:made()];
  else if ([way hasPrefix:@"click: 300 ms later a made-up key"]) later(0.3, ^{ [NSApp.mainMenu performKeyEquivalent:made()]; });
  else if ([way hasPrefix:@"click: read"]) look();
  else if ([way hasPrefix:@"click: sendAction from the item"]) [NSApp sendAction:@selector(paste:) to:nil from:thePaste];
  else if ([way hasPrefix:@"click: sendAction"]) [NSApp sendAction:@selector(paste:) to:nil from:self];
  else if ([way hasPrefix:@"click: the item of the menu bar, performed"]) [edit performActionForItemAtIndex:[edit indexOfItem:thePaste]];
  else if ([way hasPrefix:@"click: that 200 ms later"]) later(0.2, ^{ [edit performActionForItemAtIndex:[edit indexOfItem:thePaste]]; });
  else if ([way hasPrefix:@"click: an entry of ours, performed"]) [edit performActionForItemAtIndex:[edit indexOfItem:theOwn]];
}
- (void)paste:(id)x {
  if ([way containsString:@"read in the next turn"]) later(0, ^{ look(); });
  else if ([way containsString:@"read 50 ms after it"]) later(0.05, ^{ look(); });
  else if ([way containsString:@"read 1 s after it"]) later(1, ^{ look(); });
  else if ([way containsString:@"read 6 s after it"]) later(6, ^{ look(); });
  else if ([way containsString:@"read twice"]) { look(); done = NO; way = @"   and once more 300 ms later"; later(0.3, ^{ look(); }); }
  else look();
}
- (void)pasteAsPlainText:(id)x { look(); }
- (void)own:(id)x { look(); }
@end
int main(int c, char **v) {
  @autoreleasepool {
    [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
    NSMenu *bar = [NSMenu new]; NSMenuItem *first = [NSMenuItem new], *second = [NSMenuItem new]; first.submenu = [NSMenu new]; edit = [[NSMenu alloc] initWithTitle:@"Edit"]; second.submenu = edit; [bar addItem:first]; [bar addItem:second];
    thePaste = [edit addItemWithTitle:@"Paste" action:@selector(paste:) keyEquivalent:@"v"]; NSMenuItem *plain = [edit addItemWithTitle:@"Paste and Match Style" action:@selector(pasteAsPlainText:) keyEquivalent:@"v"]; plain.keyEquivalentModifierMask = NSEventModifierFlagCommand | NSEventModifierFlagShift;
    theOwn = [edit addItemWithTitle:@"Own" action:@selector(own:) keyEquivalent:@"k"]; NSApp.mainMenu = bar;
    NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 200, 500, 300) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; V *view = [V new]; w.contentView = view; [w makeFirstResponder:view]; [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    NSRect r = w.frame; CGPoint middle = CGPointMake(NSMidX(r), NSScreen.screens[0].frame.size.height - NSMidY(r) + 20);
    [NSThread detachNewThreadWithBlock:^{ for (;;) { usleep(100000); double s = since; if (s > 0 && now() - s > 1.0 && !asked) { asked = YES; if (c > 2) { char line[200]; snprintf(line, sizeof line, "screencapture -x %s", v[2]); system(line); } key(53, 0); usleep(900000); if (since == s) key(36, 0); } } }];
    [NSThread detachNewThreadWithBlock:^{
      usleep(1500000);
      if (@available(macOS 15.4, *)) dispatch_sync(dispatch_get_main_queue(), ^{ since = now(); long b = NSPasteboard.generalPasteboard.accessBehavior; since = 0; printf("  accessBehavior: %ld (1 asks, 2 is always fine, 3 never)\n", b); fflush(stdout); });
      NSArray *ways = @[@"key: read at once", @"key: as the menu gets it", @"key: as the menu gets it, read in the next turn", @"key: as the menu gets it, read 50 ms after it", @"key: as the menu gets it, read 1 s after it", @"key: as the menu gets it, read 6 s after it", @"key: as the menu gets it, read twice", @"key: given to the menu at once", @"key: given to the menu 40 ms later", @"key: given to the menu 700 ms later", @"key: sendAction from the item", @"key: sendAction",
        @"shift: paste and match style, as the menu gets it", @"own: another action by its key", @"click: read at once", @"click: sendAction from the item", @"click: sendAction from the view", @"click: the item of the menu bar, performed", @"click: that 200 ms later", @"click: an entry of ours, performed", @"nobody: read just so"];
      if (getenv("MORE")) ways = @[@"key: as the menu gets it", @"key: a made-up one for the menu bar", @"click: a made-up key for the menu bar", @"click: a made-up key for the menu bar, read 1 s after it", @"click: 300 ms later a made-up key for the menu bar", @"nobody: a made-up key for the menu bar", @"nobody: a made-up key for the menu bar, read 1 s after it", @"key: read at once", @"click: a made-up key for the menu bar, after the question"];
      int n = 0;
      for (NSString *x in ways) {
        char copy[80]; snprintf(copy, sizeof copy, "printf copy%d | pbcopy", ++n); system(copy); usleep(300000); done = NO; dispatch_sync(dispatch_get_main_queue(), ^{ way = x; });
        if ([x hasPrefix:@"key"]) key(9, kCGEventFlagMaskCommand); else if ([x hasPrefix:@"shift"]) key(9, kCGEventFlagMaskCommand | kCGEventFlagMaskShift); else if ([x hasPrefix:@"own"]) key(40, kCGEventFlagMaskCommand); else if ([x hasPrefix:@"click"]) click(middle); else if ([x hasPrefix:@"nobody: a made-up"]) dispatch_async(dispatch_get_main_queue(), ^{ [NSApp.mainMenu performKeyEquivalent:made()]; }); else dispatch_async(dispatch_get_main_queue(), ^{ look(); });
        for (int i = 0; i < 100 && !done; i++) usleep(100000);
        if (!done) { printf("  %-58s nothing read\n", x.UTF8String); fflush(stdout); }
        usleep(400000);
      }
      exit(0);
    }];
    [NSApp run];
  }
}
