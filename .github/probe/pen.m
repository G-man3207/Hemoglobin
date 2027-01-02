#import <ApplicationServices/ApplicationServices.h>
int main(int argc, char **argv) {
  CGEventSourceRef src = CGEventSourceCreate(kCGEventSourceStateHIDSystemState); static bool rubber = false;
  for (int i = 1; i < argc; i++) {
    const char *w = argv[i];
    if (!strcmp(w, "wait")) { usleep(1000 * atoi(argv[++i])); continue; }
    if (!strcmp(w, "comes") || !strcmp(w, "goes")) {
      if (!strcmp(w, "comes")) { rubber = i + 1 < argc && !strcmp(argv[i + 1], "rubber"); if (rubber) i++; }
      CGEventRef e = CGEventCreate(src); CGEventSetType(e, kCGEventTabletProximity);
      CGEventSetIntegerValueField(e, kCGTabletProximityEventPointerType, rubber ? 3 : 1); CGEventSetIntegerValueField(e, kCGTabletProximityEventEnterProximity, !strcmp(w, "comes")); CGEventSetIntegerValueField(e, kCGTabletProximityEventDeviceID, 1);
      CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(60000); continue;
    }
    if (i + 5 >= argc) return 2;
    CGPoint p = CGPointMake(atof(argv[i + 1]), atof(argv[i + 2])); double hard = atof(argv[i + 3]), x = atof(argv[i + 4]), y = atof(argv[i + 5]); i += 5;
    CGEventType t = !strcmp(w, "down") ? kCGEventLeftMouseDown : !strcmp(w, "up") ? kCGEventLeftMouseUp : !strcmp(w, "drag") ? kCGEventLeftMouseDragged : kCGEventMouseMoved;
    CGEventRef e = CGEventCreateMouseEvent(src, t, p, kCGMouseButtonLeft);
    CGEventSetIntegerValueField(e, kCGMouseEventClickState, 1); CGEventSetIntegerValueField(e, kCGMouseEventSubtype, kCGEventMouseSubtypeTabletPoint);
    CGEventSetDoubleValueField(e, kCGMouseEventPressure, hard); CGEventSetDoubleValueField(e, kCGTabletEventPointPressure, hard); CGEventSetDoubleValueField(e, kCGTabletEventTiltX, x); CGEventSetDoubleValueField(e, kCGTabletEventTiltY, y); CGEventSetIntegerValueField(e, kCGTabletEventDeviceID, 1);
    if (!strcmp(w, "point")) { CGEventSetType(e, kCGEventTabletPointer); CGEventSetLocation(e, p); }
    CGEventPost(kCGHIDEventTap, e); CFRelease(e); usleep(30000);
  }
  return 0;
}
