#import <Cocoa/Cocoa.h>
static void say(NSString *s) { FILE *f = fopen("/tmp/safari.txt", "a"); fprintf(f, "%s\n", s.UTF8String); fclose(f); }
static void tryit(NSString *when) {
  NSString *path = [NSHomeDirectory() stringByAppendingPathComponent:@"Library/Safari/Bookmarks.plist"]; NSError *e = nil;
  NSData *d = [NSData dataWithContentsOfFile:path options:0 error:&e];
  say([NSString stringWithFormat:@"%@, itself: %@", when, d ? [NSString stringWithFormat:@"%lu bytes", d.length] : [NSString stringWithFormat:@"%@ / %@", e.localizedDescription, [e.userInfo[NSUnderlyingErrorKey] localizedDescription]]]);
  NSTask *t = [NSTask new]; t.launchPath = @"/bin/sh"; t.arguments = @[@"-c", @"/usr/bin/osascript -l JavaScript -e \"$1\" \"$2\" 2>&1 | cut -c1-900", @"x",
    @"function run(a) { const all = ObjC.deepUnwrap($.NSDictionary.dictionaryWithContentsOfFile(a[0])); if (!all) return 'nothing'; const of = x => ({ name: x.URIDictionary?.title ?? x.Title, url: x.URLString, children: x.Children?.map(of) }); return JSON.stringify(of(all)) }", path];
  NSPipe *p = [NSPipe pipe]; t.standardOutput = p; NSDate *b = [NSDate date]; [t launch]; NSData *o = [p.fileHandleForReading readDataToEndOfFile]; [t waitUntilExit];
  say([NSString stringWithFormat:@"%@, a program of it (%.2f s): %@", when, -b.timeIntervalSinceNow, [[NSString alloc] initWithData:o encoding:NSUTF8StringEncoding]]);
}
int main(int n, char **v) { @autoreleasepool {
  NSApplication *app = NSApplication.sharedApplication; [app setActivationPolicy:NSApplicationActivationPolicyRegular]; [app finishLaunching]; [app activateIgnoringOtherApps:YES];
  tryit(@"before");
  NSOpenPanel *p = [NSOpenPanel openPanel]; p.canChooseDirectories = YES; p.canChooseFiles = NO; p.message = @"Safari keeps your bookmarks in this folder. Press Open to let Hemoglobin read them.";
  p.directoryURL = [NSURL fileURLWithPath:[NSHomeDirectory() stringByAppendingPathComponent:@"Library/Safari"]];
  say(@"the panel comes"); NSModalResponse r = [p runModal]; say([NSString stringWithFormat:@"the panel: %ld %@", (long)r, p.URL.path]);
  tryit(@"after"); say(@"end");
} return 0; }
