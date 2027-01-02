#include <mach/mach_time.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>
static double k; static double now(void) { return mach_absolute_time() * k; }
static int S = 10; static atomic_int over;
typedef struct { qos_class_t q; const char *name; double late[8192]; int n; } T;
static int up(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static void *waits(void *p) { T *t = p; pthread_set_qos_class_self_np(t->q, 0); double end = now() + S * 1000; while (now() < end && t->n < 8192) { double due = now() + 5; struct timespec w = { 0, 5000000 }; nanosleep(&w, 0); t->late[t->n++] = now() - due; } return 0; }
static void *works(void *p) { unsigned long long n = 0; volatile double x = 1; while (!atomic_load(&over)) { for (int i = 0; i < 100000; i++) x = x * 1.0000001 + 1e-9; n++; } *(unsigned long long *)p = n; return 0; }
int main(int n, char **a) { mach_timebase_info_data_t i; mach_timebase_info(&i); k = (double)i.numer / i.denom / 1e6; if (n > 1) S = atoi(a[1]);
  static T t[2] = { { QOS_CLASS_USER_INTERACTIVE, "a window" }, { QOS_CLASS_DEFAULT, "something ordinary" } }; pthread_t h[2], w; unsigned long long done = 0;
  for (int j = 0; j < 2; j++) pthread_create(&h[j], 0, waits, &t[j]); for (int j = 0; j < 2; j++) pthread_join(h[j], 0);
  for (int j = 0; j < 2; j++) { qsort(t[j].late, t[j].n, sizeof(double), up); printf("%s late by %.1f ms, 9 of 10 by %.1f, 99 of 100 by %.1f, most %.0f; ", t[j].name, t[j].late[t[j].n / 2], t[j].late[t[j].n * 9 / 10], t[j].late[t[j].n * 99 / 100], t[j].late[t[j].n - 1]); }
  double from = now(); pthread_create(&w, 0, works, &done); sleep(5); atomic_store(&over, 1); pthread_join(w, 0); printf("one that works gets %.0f done a ms\n", done * 100 / (now() - from)); }
