#import <Cocoa/Cocoa.h>
static void wait_for(double s) { [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:s]]; }
int main() { @autoreleasepool {
  [NSApplication sharedApplication];
  NSSpeechSynthesizer *a = [NSSpeechSynthesizer new];
  NSArray *all = @[@"Five words are selected here.", @"One.\nTwo and more words.", @"One.\n\nTwo and more words.", @"Words \uFFFC behind a thing", @"\uFFFC", @"Words\n\uFFFC\n", @"Behind that is another sentence, which is only heard when somebody has the whole page read aloud, and it takes a good while longer than the first one.", @"\nWords after a break", @"", @"Five words are selected here."];
  for (NSString *s in all) { BOOL ok = [a startSpeakingString:s]; printf("%d", ok); for (int i = 0; i < 6; i++) { wait_for(0.4); printf("%s", a.isSpeaking ? " speaks" : " -"); } printf("  %s\n", [[s stringByReplacingOccurrencesOfString:@"\n" withString:@"|"] stringByReplacingOccurrencesOfString:@"\uFFFC" withString:@"[]"].UTF8String); [a stopSpeaking]; wait_for(0.4); }
} return 0; }
