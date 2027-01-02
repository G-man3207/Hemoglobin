#import <Foundation/Foundation.h>
#include <sys/sysctl.h>

static int number(const char *name) { int v = -1; size_t n = sizeof v; return sysctlbyname(name, &v, &n, NULL, 0) ? -1 : v; }

int main(int argc, char **argv) {
  setvbuf(stdout, NULL, _IOLBF, 0);
  NSDate *began = [NSDate date];
  dispatch_queue_t q = dispatch_get_main_queue();
  dispatch_source_t s = dispatch_source_create(DISPATCH_SOURCE_TYPE_MEMORYPRESSURE, 0, DISPATCH_MEMORYPRESSURE_NORMAL | DISPATCH_MEMORYPRESSURE_WARN | DISPATCH_MEMORYPRESSURE_CRITICAL, q);
  dispatch_source_set_event_handler(s, ^{ printf("%6.2f  event %lu, the number says %d, free %d %%\n", -began.timeIntervalSinceNow, dispatch_source_get_data(s), number("kern.memorystatus_vm_pressure_level"), number("kern.memorystatus_level")); });
  dispatch_resume(s);
  __block int last = -2;
  dispatch_source_t t = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, q);
  dispatch_source_set_timer(t, DISPATCH_TIME_NOW, NSEC_PER_SEC / 10, 0);
  dispatch_source_set_event_handler(t, ^{ int v = number("kern.memorystatus_vm_pressure_level"); if (v != last) printf("%6.2f  number %d, free %d %%\n", -began.timeIntervalSinceNow, v, number("kern.memorystatus_level")); last = v; });
  dispatch_resume(t);
  dispatch_after(dispatch_time(DISPATCH_TIME_NOW, atoi(argv[1]) * NSEC_PER_SEC), q, ^{ exit(0); });
  dispatch_main();
}
