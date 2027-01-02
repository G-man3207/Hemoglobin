#include <errno.h>
#include <mach/mach.h>
#include <mach/task_policy.h>
#include <pthread.h>
#include <pthread/qos.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <time.h>
#include <unistd.h>
static void *more(void *x) { volatile double y = 0; for (time_t end = time(0) + 4; time(0) < end;) y += 1; return 0; }
int main(void) {
  char how[32] = "none"; FILE *f = fopen("/tmp/role-how", "r"); if (f) { if (fscanf(f, "%31s", how) != 1) strcpy(how, "none"); fclose(f); }
  f = fopen("/tmp/role-said", "w"); usleep(300000); errno = 0;
  if (!strncmp(how, "set", 3)) { int r = setpriority(6, 0, atoi(how + 3)); fprintf(f, "setpriority: %d, error %d; ", r, errno); errno = 0; fprintf(f, "asked again: %d; ", getpriority(6, 0)); }
  if (!strncmp(how, "cat", 3)) { task_category_policy_data_t p = { atoi(how + 3) }; fprintf(f, "task_policy_set: %d; ", task_policy_set(mach_task_self(), TASK_CATEGORY_POLICY, (task_policy_t)&p, TASK_CATEGORY_POLICY_COUNT)); }
  if (strstr(how, "qos")) fprintf(f, "qos: %d; ", pthread_set_qos_class_self_np(QOS_CLASS_USER_INITIATED, 0));
  fprintf(f, "pid %d\n", getpid()); fclose(f); pthread_t t; pthread_create(&t, 0, more, 0); more(0); pthread_join(t, 0); sleep(12); return 0;
}
