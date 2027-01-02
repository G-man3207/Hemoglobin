#include <errno.h>
#include <libproc.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/sysctl.h>
#include <sys/time.h>
#include <unistd.h>
static double now(void) { struct timeval t; gettimeofday(&t, 0); return t.tv_sec * 1000.0 + t.tv_usec / 1000.0; }
static void about(int pid, char *out, size_t most) { char all[8192]; int what[3] = { CTL_KERN, KERN_PROCARGS2, pid }; size_t size = sizeof all; *out = 0; if (sysctl(what, 3, all, &size, 0, 0)) return; char *p = all + 4; p += strlen(p); while (p < all + size && !*p) p++; snprintf(out, most, "%s", p); p += strlen(p) + 1; if (p < all + size && *p == '-') { strlcat(out, " ", most); strlcat(out, p, most); } }
int main(int c, char **v) {
  if (c > 3 && !strcmp(v[1], "set")) { int r = setpriority(6, atoi(v[2]), atoi(v[3])); printf("set: %d, error %d, now %d\n", r, r ? errno : 0, getpriority(6, atoi(v[2]))); return 0; }
  const char *name = c > 3 ? v[3] : "hemo"; static int roles[99999]; memset(roles, -1, sizeof roles); double from = now(), end = from + atof(v[2]) * 1000;
  while (now() < end) { int pids[4096], n = proc_listallpids(pids, sizeof pids); for (int i = 0; i < n; i++) { char is[64] = ""; if (pids[i] >= 99999 || proc_name(pids[i], is, sizeof is) <= 0 || strcmp(is, name)) continue;
      errno = 0; int r = getpriority(6, pids[i]); if (errno) r = -errno - 1; if (r != roles[pids[i]]) { char what[400]; about(pids[i], what, sizeof what); printf("      %6.0f ms: %d %s: %d -> %d\n", now() - from, pids[i], what + (strlen(what) > 60 ? strlen(what) - 60 : 0), roles[pids[i]], r); fflush(stdout); roles[pids[i]] = r; } }
    usleep(10000); }
  return 0; }
