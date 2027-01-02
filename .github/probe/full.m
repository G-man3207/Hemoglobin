#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
static double from; static int step;
@interface D : NSObject <NSApplicationDelegate, NSWindowDelegate> @property NSWindow *w; @property int beats; @end
@implementation D
- (void)say:(const char *)x { printf("  %5.0f ms %-28s visible %d, full %d, beats since %d\n", (CACurrentMediaTime() - from) * 1000, x, (self.w.occlusionState & NSWindowOcclusionStateVisible) != 0, (self.w.styleMask & NSWindowStyleMaskFullScreen) != 0, self.beats); self.beats = 0; fflush(stdout); }
- (void)windowWillEnterFullScreen:(NSNotification *)n { [self say:"WillEnter"]; }
- (void)windowDidEnterFullScreen:(NSNotification *)n { [self say:"DidEnter"]; }
- (void)windowWillExitFullScreen:(NSNotification *)n { [self say:"WillExit"]; }
- (void)windowDidExitFullScreen:(NSNotification *)n { [self say:"DidExit"]; }
- (void)windowDidFailToEnterFullScreen:(NSWindow *)w { [self say:"FailedToEnter"]; }
- (void)windowDidFailToExitFullScreen:(NSWindow *)w { [self say:"FailedToExit"]; }
- (void)windowDidChangeOcclusionState:(NSNotification *)n { [self say:"Occlusion"]; }
- (void)windowDidResize:(NSNotification *)n { [self say:"Resize"]; }
- (void)windowDidBecomeKey:(NSNotification *)n { [self say:"BecomeKey"]; }
- (void)windowDidResignKey:(NSNotification *)n { [self say:"ResignKey"]; }
- (void)beat:(id)x { self.beats++; }
- (void)go { step++; from = CACurrentMediaTime(); if (step > 4) { [NSApp terminate:nil]; return; } printf("--- turn %d\n", step); self.beats = 0; [self.w toggleFullScreen:nil]; [self performSelector:@selector(go) withObject:nil afterDelay:2.5]; }
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    self.w = [[NSWindow alloc] initWithContentRect:NSMakeRect(80, 100, 800, 500) styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskResizable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskFullSizeContentView backing:NSBackingStoreBuffered defer:NO];
    self.w.collectionBehavior = NSWindowCollectionBehaviorFullScreenPrimary; self.w.delegate = self; self.w.contentView.wantsLayer = YES; self.w.contentView.layer.backgroundColor = NSColor.systemTealColor.CGColor;
    from = CACurrentMediaTime(); [self.w makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES];
    CADisplayLink *l = [self.w.contentView displayLinkWithTarget:self selector:@selector(beat:)]; [l addToRunLoop:NSRunLoop.mainRunLoop forMode:NSRunLoopCommonModes];
    [self performSelector:@selector(go) withObject:nil afterDelay:2]; }
@end
int main(void) { @autoreleasepool { NSApplication *a = NSApplication.sharedApplication; a.activationPolicy = NSApplicationActivationPolicyRegular; D *d = [D new]; a.delegate = d; [a run]; } }
