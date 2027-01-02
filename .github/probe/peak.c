#include <libproc.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/resource.h>
int main(int c, char **v) { for (int i = 1; i < c; i++) { struct rusage_info_v4 r; if (proc_pid_rusage(atoi(v[i]), RUSAGE_INFO_V4, (rusage_info_t *)&r)) continue; printf("%.0f now, %.0f at most; ", r.ri_phys_footprint / 1048576.0, r.ri_lifetime_max_phys_footprint / 1048576.0); } printf("\n"); }
