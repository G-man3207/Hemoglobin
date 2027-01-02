#include <mach/mach.h>
#include <mach/mach_time.h>
#include <mach/task_policy.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
static double ms(uint64_t t) { mach_timebase_info_data_t b; mach_timebase_info(&b); return (double)t * b.numer / b.denom / 1e6; }
int main(int c, char **v) {
  if (c > 1 && !strcmp(v[1], "cost")) { task_category_policy_data_t p = { TASK_DEFAULT_APPLICATION }; uint64_t a = mach_absolute_time(); int bad = 0; for (int i = 0; i < 100000; i++) bad += task_policy_set(mach_task_self(), TASK_CATEGORY_POLICY, (task_policy_t)&p, TASK_CATEGORY_POLICY_COUNT) != 0;
    printf("one task_policy_set takes %.2f microseconds (%d of 100,000 refused)\n", ms(mach_absolute_time() - a) / 100, bad); return 0; }
  if (c < 4) return 1;
  task_t task; kern_return_t k = task_for_pid(mach_task_self(), atoi(v[1]), &task); if (k) { printf("can't have process %s: %s\n", v[1], mach_error_string(k)); return 1; }
  thread_act_array_t all; mach_msg_type_number_t n; if ((k = task_threads(task, &all, &n))) { printf("no threads: %s\n", mach_error_string(k)); return 1; }
  int hold = atoi(v[2]), times = atoi(v[3]), bad = 0; double most = 0; for (int i = 0; i < times; i++) { uint64_t a = mach_absolute_time(); if (hold) { bad += thread_suspend(all[0]) != 0; while (ms(mach_absolute_time() - a) < hold); double t = ms(mach_absolute_time() - a); thread_resume(all[0]); if (t > most) most = t; } int rest = 1000000 - hold * 1000 - (i * 37000) % 20000; usleep(rest > 200000 ? rest : 200000); }
  if (bad || most > hold + 15) printf("(the first of %d threads, %d times refused, held for %.0f ms at the most) ", n, bad, most); return 0; }
