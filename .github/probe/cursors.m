#import <Cocoa/Cocoa.h>
#import <objc/runtime.h>
int main(int n, char **a) { @autoreleasepool { [NSApplication sharedApplication]; Class c = [NSCursor class]; unsigned int k = 0; Method *all = class_copyMethodList(object_getClass(c), &k); NSMutableArray *names = [NSMutableArray new];
  for (unsigned int i = 0; i < k; i++) { NSString *s = NSStringFromSelector(method_getName(all[i])); if (method_getNumberOfArguments(all[i]) == 2 && [s.lowercaseString containsString:@"cursor"]) [names addObject:s]; }
  for (NSString *s in [names sortedArrayUsingSelector:@selector(compare:)]) { if ([s isEqual:@"currentCursor"] || [s isEqual:@"currentSystemCursor"]) continue; char t = 0; Method m = class_getClassMethod(c, NSSelectorFromString(s)); method_getReturnType(m, &t, 1); if (t != '@') { printf("  %s: gives %c\n", s.UTF8String, t); continue; }
    @try { NSCursor *x = [c performSelector:NSSelectorFromString(s)]; if (![x isKindOfClass:c]) { printf("  %s: %s\n", s.UTF8String, x ? object_getClassName(x) : "nothing"); continue; }
      NSMutableString *r = [NSMutableString new]; for (NSImageRep *p in x.image.representations) [r appendFormat:@" %ldx%ld", (long)p.pixelsWide, (long)p.pixelsHigh];
      printf("  %s: %.0fx%.0f, pixels%s, points at %.1f %.1f\n", s.UTF8String, x.image.size.width, x.image.size.height, r.UTF8String, x.hotSpot.x, x.hotSpot.y);
      NSBitmapImageRep *b = nil; for (NSImageRep *p in x.image.representations) if ([p isKindOfClass:[NSBitmapImageRep class]] && (!b || p.pixelsWide > b.pixelsWide)) b = (id)p; if (!b) b = [NSBitmapImageRep imageRepWithData:x.image.TIFFRepresentation];
      [[b representationUsingType:NSBitmapImageFileTypePNG properties:@{}] writeToFile:[NSString stringWithFormat:@"%s/%@.png", a[1], s] atomically:YES];
    } @catch (NSException *e) { printf("  %s: %s\n", s.UTF8String, e.reason.UTF8String); } } } return 0; }
