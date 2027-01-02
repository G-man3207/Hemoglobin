#import <Foundation/Foundation.h>
#import <IOKit/hidsystem/IOHIDLib.h>
#import <IOKit/hidsystem/IOHIDParameter.h>
#import <ApplicationServices/ApplicationServices.h>
int main(int n, char **a) { io_service_t s = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching(kIOHIDSystemClass)); io_connect_t c = 0; kern_return_t k = IOServiceOpen(s, mach_task_self(), kIOHIDParamConnectType, &c); bool is = false;
  if (n > 1 && strcmp(a[1], "is")) { bool on = !strcmp(a[1], "on"); kern_return_t r = IOHIDSetModifierLockState(c, kIOHIDCapsLockState, on); CGEventRef e = CGEventCreateKeyboardEvent(NULL, 57, on); CGEventSetType(e, kCGEventFlagsChanged); CGEventSetFlags(e, on ? kCGEventFlagMaskAlphaShift : 0); CGEventPost(kCGHIDEventTap, e); printf("open %x set %x ", k, r); usleep(300000); }
  IOHIDGetModifierLockState(c, kIOHIDCapsLockState, &is); printf("caps %d, flags %llx\n", is, (unsigned long long)CGEventSourceFlagsState(kCGEventSourceStateHIDSystemState)); }
