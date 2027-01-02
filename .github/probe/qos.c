#include <pthread.h>
#include <pthread/qos.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <mach/mach_time.h>
#include <unistd.h>
extern char **environ;
static const char *name(qos_class_t q) { switch (q) { case QOS_CLASS_USER_INTERACTIVE: return "interactive"; case QOS_CLASS_USER_INITIATED: return "initiated"; case QOS_CLASS_DEFAULT: return "default"; case QOS_CLASS_UTILITY: return "utility"; case QOS_CLASS_BACKGROUND: return "background"; default: return "unspecified"; } }
static void *tell(void *x) { printf("  %s: %s\n", (const char *)x, name(qos_class_self())); return NULL; }
static void in_thread(const char *what) { pthread_t t; pthread_create(&t, NULL, tell, (void *)what); pthread_join(t, NULL); }
static double ms(void) { static mach_timebase_info_data_t b; if (!b.denom) mach_timebase_info(&b); return (double)mach_absolute_time() * b.numer / b.denom / 1e6; }
static int order(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int c, char **v) {
    setvbuf(stdout, NULL, _IOLBF, 0);
    if (c > 1 && !strcmp(v[1], "child")) { tell("its main thread as a child of that one"); return 0; }
    if (c > 3) {
        qos_class_t q = !strcmp(v[2], "interactive") ? QOS_CLASS_USER_INTERACTIVE : !strcmp(v[2], "initiated") ? QOS_CLASS_USER_INITIATED : !strcmp(v[2], "utility") ? QOS_CLASS_UTILITY : 0; if (q) { int e = pthread_set_qos_class_self_np(q, 0); if (e) printf("refused: %d\n", e); }
        int n = atoi(v[3]) * 60; double *late = calloc(n, 8), *took = calloc(n, 8), next = ms() + 100; volatile double x = 1;
        for (int i = 0; i < n; i++, next += 1000 / 60.0) { double left = next - ms(); if (left > 0) usleep(left * 1000); double from = ms(); late[i] = from - next; if (late[i] < 0) late[i] = 0; for (int k = 0; k < 1200000; k++) x = x * 1.0000001 + 0.5; took[i] = ms() - from; if (ms() > next + 1000 / 60.0) next = ms() - 1000 / 60.0; }
        qsort(late, n, 8, order); qsort(took, n, 8, order); printf("  %-12s begins %.1f ms late in the middle, %.1f at nine tenths, %.1f at most; the work takes %.1f, %.1f, %.1f ms\n", v[2], late[n / 2], late[n * 9 / 10], late[n - 1], took[n / 2], took[n * 9 / 10], took[n - 1]); return 0; }
    tell("the main thread as it is"); in_thread("a new thread"); pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0); tell("the main thread once it said so"); in_thread("a new thread after that");
    pid_t p; char *a[] = { v[0], "child", NULL }; posix_spawn(&p, v[0], NULL, NULL, a, environ); waitpid(p, NULL, 0); return 0; }
