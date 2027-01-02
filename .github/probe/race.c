#include <libproc.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <time.h>
#include <unistd.h>
static atomic_int ends, begun; static atomic_long refused, tried, small_refused, threads_without;
static int huge;
static void *wants_much(void *x) { while (!ends) { if (!huge) { usleep(10); continue; } void *p = mmap(0, 16ull << 30, 0, MAP_ANON | MAP_PRIVATE | MAP_NORESERVE, -1, 0); if (p == MAP_FAILED) refused++; else munmap(p, 16ull << 30); } return 0; }
static void *wants_little(void *x) { for (int i = 0; i < 20; i++) { size_t n = i % 2 ? 300000 : 200; char *p = malloc(n); tried++; if (!p) small_refused++; else { p[0] = 1; free(p); } } char *q = mmap(0, 1 << 20, 3, MAP_ANON | MAP_PRIVATE, -1, 0); if (q == MAP_FAILED) threads_without++; else munmap(q, 1 << 20); return 0; }
int main(int c, char **v) {
  struct proc_taskinfo t; proc_pidinfo(getpid(), PROC_PIDTASKINFO, 0, &t, sizeof t);
  if (atoi(v[2])) { struct rlimit l = { t.pti_virtual_size + (8ull << 30), t.pti_virtual_size + (8ull << 30) }; if (setrlimit(RLIMIT_AS, &l)) perror("setrlimit"); }
  huge = atoi(v[3]);
  pthread_t a; pthread_create(&a, 0, wants_much, 0);
  time_t end = time(0) + atoi(v[1]); long n = 0, none = 0;
  while (time(0) < end) { pthread_t b[4]; int ok[4]; for (int i = 0; i < 4; i++) { ok[i] = !pthread_create(&b[i], 0, wants_little, 0); n++; none += !ok[i]; } for (int i = 0; i < 4; i++) if (ok[i]) pthread_join(b[i], 0); }
  ends = 1; pthread_join(a, 0);
  printf("limit %s, huge ones %s: %ld threads, %ld could not begin; %ld huge ones refused; of %ld small pieces %ld refused, of 1 MB by mmap %ld\n", v[2], v[3], n, none, (long)refused, (long)tried, (long)small_refused, (long)threads_without);
}
