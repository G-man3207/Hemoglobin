#import <Cocoa/Cocoa.h>
@interface VMode : NSObject
- (instancetype)initWithWidth:(unsigned)w height:(unsigned)h refreshRate:(double)r;
@end
@interface VSettings : NSObject
@property unsigned hiDPI;
@property (retain) NSArray *modes;
@end
@interface VDescriptor : NSObject
@property (retain) dispatch_queue_t queue;
@property (retain) NSString *name;
@property unsigned maxPixelsWide, maxPixelsHigh, productID, vendorID, serialNum;
@property CGSize sizeInMillimeters;
@property CGPoint redPrimary, greenPrimary, bluePrimary, whitePoint;
@end
@interface VDisplay : NSObject
- (instancetype)initWithDescriptor:(id)d;
- (BOOL)applySettings:(id)s;
@property (readonly) unsigned displayID;
@end
static void tell(void) {
    for (NSScreen *s in NSScreen.screens) printf("  %s at %g,%g %gx%g, free %g,%g %gx%g, %g pixels a point, %ld a second\n", s.localizedName.UTF8String, s.frame.origin.x, s.frame.origin.y, s.frame.size.width, s.frame.size.height, s.visibleFrame.origin.x, s.visibleFrame.origin.y, s.visibleFrame.size.width, s.visibleFrame.size.height, s.backingScaleFactor, (long)s.maximumFramesPerSecond);
    fflush(stdout);
}
int main(int argc, char **argv) { @autoreleasepool {
    [NSApplication sharedApplication];
    if (argc < 6) { tell(); return 0; }
    unsigned w = atoi(argv[1]), h = atoi(argv[2]), fine = atoi(argv[3]); int x = atoi(argv[4]), y = atoi(argv[5]);
    VDescriptor *d = [[NSClassFromString(@"CGVirtualDisplayDescriptor") alloc] init];
    if (!d) { printf("  macOS has no such class\n"); return 1; }
    d.queue = dispatch_get_main_queue(); d.name = @"Pretended"; d.maxPixelsWide = w * (fine + 1); d.maxPixelsHigh = h * (fine + 1); d.sizeInMillimeters = CGSizeMake(w * 0.25, h * 0.25);
    d.productID = 0x1234; d.vendorID = 0x3456; d.serialNum = 1 + fine;
    d.redPrimary = CGPointMake(0.64, 0.33); d.greenPrimary = CGPointMake(0.30, 0.60); d.bluePrimary = CGPointMake(0.15, 0.06); d.whitePoint = CGPointMake(0.3127, 0.3290);
    VDisplay *v = [[NSClassFromString(@"CGVirtualDisplay") alloc] initWithDescriptor:d];
    VSettings *s = [[NSClassFromString(@"CGVirtualDisplaySettings") alloc] init]; s.hiDPI = fine;
    s.modes = @[[[NSClassFromString(@"CGVirtualDisplayMode") alloc] initWithWidth:w height:h refreshRate:getenv("RATE") ? atof(getenv("RATE")) : 60]];
    BOOL ok = [v applySettings:s];
    printf("  a screen of its own: %s, number %u\n", ok ? "yes" : "NO", v.displayID); fflush(stdout);
    if (!ok) return 1;
    sleep(1);
    CGDisplayConfigRef c; CGError e = CGBeginDisplayConfiguration(&c);
    CGConfigureDisplayMirrorOfDisplay(c, v.displayID, kCGNullDirectDisplay);
    if (argc > 6) { CGDirectDisplayID all[8]; uint32_t n = 0; CGGetActiveDisplayList(8, all, &n); for (uint32_t i = 0; i < n; i++) if (all[i] != v.displayID) CGConfigureDisplayOrigin(c, all[i], w, 0); }
    CGConfigureDisplayOrigin(c, v.displayID, x, y); e = CGCompleteDisplayConfiguration(c, kCGConfigureForSession);
    if (e) printf("  its place: error %d\n", e);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{ tell(); });
    [NSApp run];
} return 0; }
