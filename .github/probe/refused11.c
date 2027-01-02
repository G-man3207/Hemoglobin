#include <errno.h>
#include <libproc.h>
#include <sandbox.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <unistd.h>
int sandbox_init(const char *profile, uint64_t flags, char **errorbuf);
static long long space(void) { struct proc_taskinfo t; return proc_pidinfo(getpid(), PROC_PIDTASKINFO, 0, &t, sizeof t) == sizeof t ? (long long)(t.pti_virtual_size >> 20) : -1; }
static void *ask(const char *what, void *at, size_t n, int how) { long long b = space(); void *p = mmap(at, n, how, MAP_PRIVATE | MAP_ANON | MAP_NORESERVE, -1, 0); int e = errno; printf("  %s: %s, counted %+lld MB\n", what, p == MAP_FAILED ? strerror(e) : "there", space() - b); return p; }
int main(int n, char **a) {
  setvbuf(stdout, 0, _IONBF, 0); size_t room = (size_t)(n > 1 ? atoi(a[1]) : 12) << 30; int skips = n > 2; struct rlimit l;
  l.rlim_cur = l.rlim_max = ((rlim_t)space() << 20) + room; printf("  the limit: %lld MB now and %zu more: %s\n", space(), room >> 20, setrlimit(RLIMIT_AS, &l) ? strerror(errno) : "set");
  if (!skips) { ask("16 GB at a wished place", (void *)0x3B2000000000, 16ull << 30, PROT_NONE); ask("16 GB anywhere", 0, 16ull << 30, PROT_NONE); ask("1 GB", 0, 1ull << 30, PROT_NONE); void *volatile p = malloc(16ull << 30); printf("  malloc of 16 GB: %s, %lld MB now\n", p ? "there" : "refused", space()); }
  ask("64 MB", 0, 64 << 20, PROT_READ | PROT_WRITE); char *why = 0; int r = sandbox_init("(version 1)(allow default)", 0, &why); printf("  sandbox_init: %d %s\n", r, why ? why : ""); return 0; }
