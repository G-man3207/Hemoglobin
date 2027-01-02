#import <Cocoa/Cocoa.h>
#include <spawn.h>
#include <sys/wait.h>
#include <time.h>
extern char **environ;
static FILE *out;
static double began;
static double now(void) { struct timespec t; clock_gettime(CLOCK_REALTIME, &t); return t.tv_sec * 1e3 + t.tv_nsec / 1e6; }
static void say(const char *what) { fprintf(out, " %s=%.0f", what, now() - began); fflush(out); }

@interface Head : NSObject <NSApplicationDelegate>
@end
static NSWindow *w;
static void buttons(const char *when) {
    NSButton *b = [w standardWindowButton:NSWindowZoomButton];
    NSRect r = [b convertRect:b.bounds toView:nil];
    fprintf(out, " %s:buttons=%.2f,bar=%.2f", when, NSMaxX(r), w.frame.size.height - NSMaxY(w.contentLayoutRect)); fflush(out);
}
static void open_window(void) {
    w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 900, 600) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable | NSWindowStyleMaskFullSizeContentView backing:NSBackingStoreBuffered defer:NO];
    w.releasedWhenClosed = NO; w.restorable = NO; w.title = @"Born"; w.titleVisibility = NSWindowTitleHidden; w.titlebarAppearsTransparent = YES; w.titlebarSeparatorStyle = NSTitlebarSeparatorStyleNone;
    w.toolbar = [[NSToolbar alloc] initWithIdentifier:@"hemo"]; w.toolbarStyle = NSWindowToolbarStyleUnifiedCompact;
    buttons("made");
    [w center]; [w makeKeyAndOrderFront:nil]; say("window"); buttons("shown");
}
@implementation Head
- (void)applicationWillFinishLaunching:(NSNotification *)n { say("will"); }
- (void)application:(NSApplication *)app openURLs:(NSArray<NSURL *> *)urls { say("link"); }
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    say("did");
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 700 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ buttons("later"); fprintf(out, "\n"); fclose(out); exit(0); });
}
@end
int main(int c, char **v) {
    if (c < 2 || strcmp(v[1], "--cocoa")) {
        char *again[] = {v[0], "--cocoa", NULL}; pid_t p; int s;
        FILE *f = fopen("/tmp/born.main", "w"); fprintf(f, "%.0f", now()); fclose(f);
        posix_spawn(&p, v[0], NULL, NULL, again, environ); waitpid(p, &s, 0); return 0;
    }
    @autoreleasepool {
        FILE *f = fopen("/tmp/born.at", "r"); if (f) { fscanf(f, "%lf", &began); fclose(f); }
        double first = 0; f = fopen("/tmp/born.main", "r"); if (f) { fscanf(f, "%lf", &first); fclose(f); }
        out = fopen("/tmp/born.txt", "a"); fprintf(out, "program=%.0f", first - began); say("app");
        NSApplication *a = NSApplication.sharedApplication; a.activationPolicy = NSApplicationActivationPolicyRegular;
        static Head *h; h = [Head new]; a.delegate = h; say("ready");
        dispatch_async(dispatch_get_main_queue(), ^{ say("queue"); open_window(); });
        [a run];
    }
    return 0;
}
