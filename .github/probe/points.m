#import <Cocoa/Cocoa.h>
int main(int n, char **a) { @autoreleasepool { [NSApplication sharedApplication]; NSCursor *c = [NSCursor currentSystemCursor]; if (!c) { puts("none"); return 0; }
  NSMutableString *s = [NSMutableString new]; for (NSImageRep *r in c.image.representations) [s appendFormat:@" %ldx%ld", (long)r.pixelsWide, (long)r.pixelsHigh];
  printf("%.0fx%.0f points, pixels%s, points at %.1f %.1f\n", c.image.size.width, c.image.size.height, s.UTF8String, c.hotSpot.x, c.hotSpot.y);
  if (n > 1) { NSBitmapImageRep *b = [NSBitmapImageRep imageRepWithData:c.image.TIFFRepresentation]; [[b representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:@(a[1]) atomically:YES]; } } }
