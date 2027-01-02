#import <Foundation/Foundation.h>
#import <GameController/GameController.h>
#import <objc/runtime.h>
static GCController *one; static BOOL is_here, began; static int step;
static NSString *kind(id me, SEL s) { return @"Xbox One"; } static NSString *maker(id me, SEL s) { return @"Xbox Wireless Controller"; }
static void moved(GCControllerElement *e) { GCExtendedGamepad *g = one.extendedGamepad; if (g.valueChangedHandler) g.valueChangedHandler(g, e); }
static void next(void) {
  GCExtendedGamepad *g = one.extendedGamepad; NSArray *all = @[g.buttonA, g.buttonB, g.buttonX, g.buttonY, g.leftShoulder, g.rightShoulder, g.leftTrigger, g.rightTrigger, g.buttonOptions ?: NSNull.null, g.buttonMenu ?: NSNull.null, g.leftThumbstickButton ?: NSNull.null, g.rightThumbstickButton ?: NSNull.null, @"up", @"down", @"left", @"right", g.buttonHome ?: NSNull.null];
  int k = step / 2, down = step % 2 == 0; step++;
  if (k < 17) { id x = all[k]; if (x == NSNull.null) NSLog(@"stand-in: there is no button %d", k); else if ([x isKindOfClass:NSString.class]) { [g.dpad setValueForXAxis:down ? ([x isEqual:@"left"] ? -1 : [x isEqual:@"right"] ? 1 : 0) : 0 yAxis:down ? ([x isEqual:@"up"] ? 1 : [x isEqual:@"down"] ? -1 : 0) : 0]; moved(g.dpad); } else { [(GCControllerButtonInput *)x setValue:down ? (k == 6 ? 0.75 : 1) : 0]; moved(x); } }
  else if (k == 17) { [g.leftThumbstick setValueForXAxis:down ? -1 : 0 yAxis:down ? 1 : 0]; moved(g.leftThumbstick); [g.rightThumbstick setValueForXAxis:down ? 1 : 0 yAxis:down ? -1 : 0]; moved(g.rightThumbstick); }
  else if (k == 18) { if (down) { is_here = NO; [NSNotificationCenter.defaultCenter postNotificationName:GCControllerDidDisconnectNotification object:one]; } else { is_here = YES; [NSNotificationCenter.defaultCenter postNotificationName:GCControllerDidConnectNotification object:one]; } }
  else { step = 0; } dispatch_after(dispatch_time(0, (k == 18 ? 900 : 110) * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); });
}
static NSArray *listed(id me, SEL s) { if (!began) { began = YES; NSLog(@"stand-in: somebody asks for the list"); dispatch_after(dispatch_time(0, 1500 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ next(); }); } return is_here ? @[one] : @[]; }
__attribute__((constructor)) static void begin(void) {
  if (![NSProcessInfo.processInfo.arguments containsObject:@"--cocoa"]) return; is_here = YES; one = [GCController controllerWithExtendedGamepad]; Class c = object_getClass(one);
  class_replaceMethod(c, @selector(productCategory), (IMP)kind, "@@:"); class_replaceMethod(c, @selector(vendorName), (IMP)maker, "@@:"); method_setImplementation(class_getClassMethod(GCController.class, @selector(controllers)), (IMP)listed); NSLog(@"stand-in: here, %s", class_getName(c));
}
