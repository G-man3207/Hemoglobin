#import <Cocoa/Cocoa.h>
@interface Own : NSView @property double done; @end
@implementation Own
- (void)drawRect:(NSRect)r {
  NSRect b = self.bounds;
  [NSApp.applicationIconImage drawInRect:b];
  NSRect t = NSMakeRect(b.size.width * 0.12, b.size.height * 0.12, b.size.width * 0.76, b.size.height * 0.1);
  [[NSColor colorWithWhite:0 alpha:0.6] set]; [[NSBezierPath bezierPathWithRoundedRect:t xRadius:t.size.height / 2 yRadius:t.size.height / 2] fill];
  NSRect f = NSInsetRect(t, 1.5, 1.5); f.size.width = MAX(f.size.height, f.size.width * self.done);
  [NSColor.whiteColor set]; [[NSBezierPath bezierPathWithRoundedRect:f xRadius:f.size.height / 2 yRadius:f.size.height / 2] fill];
}
@end
static void say(NSString *s) { [[s stringByAppendingFormat:@" %@\n", NSStringFromSize(NSApp.dockTile.size)] writeToFile:@"/tmp/dock.txt" atomically:YES encoding:NSUTF8StringEncoding error:nil]; }
static NSBox *box(NSRect r, NSColor *c) { NSBox *b = [[NSBox alloc] initWithFrame:r]; b.boxType = NSBoxCustom; b.borderWidth = 0; b.cornerRadius = r.size.height / 2; b.fillColor = c; b.titlePosition = NSNoTitle; return b; }
int main(int n, char **v) { @autoreleasepool {
  NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular]; [app finishLaunching];
  NSDockTile *d = app.dockTile;
  void (^rest)(double) = ^(double s) { [NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; };
  rest(4); say(@"plain"); rest(5);
  NSRect all = NSMakeRect(0, 0, d.size.width, d.size.height);
  NSImageView *i = [NSImageView imageViewWithImage:app.applicationIconImage]; i.frame = all;
  NSProgressIndicator *p = [[NSProgressIndicator alloc] initWithFrame:NSMakeRect(all.size.width * 0.12, all.size.height * 0.1, all.size.width * 0.76, 14)];
  p.style = NSProgressIndicatorStyleBar; p.indeterminate = NO; p.maxValue = 1; p.doubleValue = 0.35; [i addSubview:p];
  d.contentView = i; [d display]; rest(1); say(@"indicator"); rest(5);
  i = [NSImageView imageViewWithImage:app.applicationIconImage]; i.frame = all;
  double w = all.size.width, h = all.size.height; NSRect t = NSMakeRect(w * 0.12, h * 0.12, w * 0.76, h * 0.1), f = NSInsetRect(t, 1.5, 1.5); f.size.width *= 0.35;
  [i addSubview:box(t, [NSColor colorWithWhite:0 alpha:0.6])]; NSBox *full = box(f, NSColor.whiteColor); [i addSubview:full];
  d.contentView = i; [d display]; rest(1); say(@"boxes"); rest(5);
  f.size.width = (w * 0.76 - 3) * 0.8; full.frame = f; rest(1); say(@"boxes wider, not shown"); rest(4); [d display]; rest(1); say(@"boxes wider"); rest(5);
  Own *o = [[Own alloc] initWithFrame:all]; o.done = 0.35; d.contentView = o; [d display]; rest(1); say(@"own"); rest(5);
  d.contentView = nil; [d display]; rest(1); say(@"back"); rest(5);
  d.badgeLabel = @"2"; rest(1); say(@"badge"); rest(5);
  say(@"end");
} return 0; }
