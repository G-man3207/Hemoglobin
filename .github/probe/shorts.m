#import <Cocoa/Cocoa.h>
#import <sandbox.h>
extern int sandbox_init(const char *profile, uint64_t flags, char **errorbuf);
static double ms(void) { return CFAbsoluteTimeGetCurrent() * 1000; }
int main(int argc, char **argv) { @autoreleasepool {
  setvbuf(stdout, NULL, _IOLBF, 0); [NSApplication sharedApplication]; [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
  if (argc > 1 && !strcmp(argv[1], "locked")) {
    NSString *home = NSHomeDirectory();
    NSString *r = [NSString stringWithFormat:@"(version 1)(allow default)(deny network* process-exec* process-fork process-info* job-creation appleevent-send lsopen file-write* user-preference-write device-camera device-microphone signal)(deny mach-lookup (global-name \"com.apple.metadata.mds\") (global-name \"com.apple.xpc.smd\"))(allow signal process-info* (target self))(deny file-read-data (subpath \"%@\") (subpath \"/Volumes\") (subpath \"/private/tmp\"))(allow file-read-data (subpath \"%@/Library/Input Methods\") (subpath \"%@/Library/Keyboard Layouts\") (subpath \"%@/Library/Fonts\") (subpath \"%@/Library/Security\"))", home, home, home, home, home];
    char *why = NULL; printf("locked: %d %s\n", sandbox_init(r.UTF8String, 0, &why), why ?: "");
  }
  NSSpellChecker *c = [NSSpellChecker sharedSpellChecker];
  for (int k = 0; k < 3; k++) { double t = ms(); NSDictionary *d = c.userReplacementsDictionary; printf("  the dictionary: %s (%.1f ms)\n", [[d description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String, ms() - t); [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]]; }
  printf("  replacement is on: %d, correction: %d, quotes: %d\n", [NSSpellChecker isAutomaticTextReplacementEnabled], [NSSpellChecker isAutomaticSpellingCorrectionEnabled], [NSSpellChecker isAutomaticQuoteSubstitutionEnabled]);
  for (NSString *s in @[@"omw ", @"Omw ", @"OMW ", @"(omw ", @"xomw ", @"omw!", @"omw", @"@@ ", @"@@", @"x@@ ", @"a @@.", @"omw2 ", @"omw's "]) {
    double t = ms(); NSArray *a = [c checkString:s range:NSMakeRange(0, s.length) types:NSTextCheckingTypeReplacement options:nil inSpellDocumentWithTag:0 orthography:NULL wordCount:NULL];
    printf("  “%s”:", s.UTF8String); for (NSTextCheckingResult *r in a) printf(" %lu+%lu -> “%s”", r.range.location, r.range.length, r.replacementString.UTF8String); printf(" (%.1f ms)\n", ms() - t);
  }
  if (argc > 1) return 0;
  NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 300, 400, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO]; NSTextView *v = [[NSTextView alloc] initWithFrame:NSMakeRect(0, 0, 400, 200)];
  w.contentView = v; [w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; [w makeFirstResponder:v]; v.automaticTextReplacementEnabled = YES; v.automaticSpellingCorrectionEnabled = NO; v.automaticQuoteSubstitutionEnabled = NO;
  for (NSString *s in @[@"omw now", @"Omw now", @"(omw) now", @"xomw now", @"omw!", @"omw\nnow", @"@@ now", @"a@@ now", @"@@.", @"omw, now", @"omw"]) {
    v.string = @"";
    for (NSUInteger i = 0; i < s.length; i++) { NSString *k = [s substringWithRange:NSMakeRange(i, 1)]; if ([k isEqual:@"\n"]) [v insertNewline:nil]; else [v insertText:k replacementRange:NSMakeRange(NSNotFound, 0)]; [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.12]]; }
    [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.3]];
    NSString *before = [v.string stringByReplacingOccurrencesOfString:@"\n" withString:@"↩"]; printf("  typed “%s”: “%s”\n", [s stringByReplacingOccurrencesOfString:@"\n" withString:@"↩"].UTF8String, before.UTF8String);
  }
} return 0; }
