#import <Cocoa/Cocoa.h>
static NSString *how; static NSMutableString *text; static BOOL quiet = NO;
static void say(NSString *s) { if (!quiet) { printf("      %s\n", s.UTF8String); fflush(stdout); } }
@interface V : NSView <NSTextInputClient> @end
@implementation V
- (BOOL)acceptsFirstResponder { return YES; }
- (NSUInteger)before { return [how isEqual:@"reads"] ? 0 : 1000; }
- (void)keyDown:(NSEvent *)e { say([NSString stringWithFormat:@"-- the key “%@”", e.characters]); [self.inputContext handleEvent:e]; self.window.title = text; }
- (void)insertText:(id)s replacementRange:(NSRange)r { NSString *t = [s isKindOfClass:NSAttributedString.class] ? [s string] : s; say([NSString stringWithFormat:@"insertText “%@” in the place of %@", t, NSStringFromRange(r)]);
  if (r.location == NSNotFound) { [text appendString:t]; return; } NSInteger at = (NSInteger)r.location - (NSInteger)self.before; if (at < 0 || at + r.length > text.length) { say(@"  which isn't there"); return; } [text replaceCharactersInRange:NSMakeRange(at, r.length) withString:t]; }
- (void)doCommandBySelector:(SEL)s { say([@"command " stringByAppendingString:NSStringFromSelector(s)]); if (s == @selector(deleteBackward:) && text.length) [text deleteCharactersInRange:NSMakeRange(text.length - 1, 1)]; }
- (void)setMarkedText:(id)s selectedRange:(NSRange)a replacementRange:(NSRange)b { say(@"setMarkedText"); } - (void)unmarkText { say(@"unmarkText"); }
- (NSRange)selectedRange { return NSMakeRange(self.before + text.length, 0); } - (NSRange)markedRange { return NSMakeRange(NSNotFound, 0); } - (BOOL)hasMarkedText { return NO; }
- (NSAttributedString *)attributedSubstringForProposedRange:(NSRange)r actualRange:(NSRangePointer)a {
  NSString *out = nil; NSInteger at = (NSInteger)r.location - (NSInteger)self.before, end = at + r.length; if (at < 0) at = 0; if (end > (NSInteger)text.length) end = text.length;
  if (![how isEqual:@"blind"] && end > at) { out = [text substringWithRange:NSMakeRange(at, end - at)]; if (a) *a = NSMakeRange(at + self.before, end - at); }
  say([NSString stringWithFormat:@"what is at %@? “%@”", NSStringFromRange(r), out ?: @"nothing"]); return out ? [[NSAttributedString alloc] initWithString:out] : nil; }
- (NSArray *)validAttributesForMarkedText { return @[]; } - (NSUInteger)characterIndexForPoint:(NSPoint)p { return NSNotFound; }
- (NSRect)firstRectForCharacterRange:(NSRange)r actualRange:(NSRangePointer)a { return [self.window convertRectToScreen:NSMakeRect(20, 100, 1, 20)]; }
@end
int main(int c, char **v) { @autoreleasepool {
  how = c > 1 ? @(v[1]) : @"blind"; text = [NSMutableString new]; [NSApplication sharedApplication]; NSApp.activationPolicy = NSApplicationActivationPolicyRegular;
  NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 300, 400, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; V *x = [[V alloc] initWithFrame:NSMakeRect(0, 0, 400, 200)]; w.contentView = x; [w makeKeyAndOrderFront:nil]; [w makeFirstResponder:x]; [NSApp activateIgnoringOtherApps:YES];
  printf("      the setting: %d\n", [NSSpellChecker isAutomaticPeriodSubstitutionEnabled]); fflush(stdout); [NSApp run];
} }
