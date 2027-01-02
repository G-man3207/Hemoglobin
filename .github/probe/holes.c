#include <mach/mach.h>
#include <mach/mach_time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
static double now(void) { static mach_timebase_info_data_t t; if (!t.denom) mach_timebase_info(&t); return mach_absolute_time() * (double)t.numer / t.denom / 1e6; }
static double foot(void) { task_vm_info_data_t i; mach_msg_type_number_t n = TASK_VM_INFO_COUNT; task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&i, &n); return i.phys_footprint / 1048576.0; }
int main(void) { for (size_t mb = 256; mb <= 1024; mb *= 4) for (int holes = 1000; holes <= 4000; holes *= 4) { size_t all = mb << 20, step = all / holes, hole = step / 2 & ~(size_t)16383; if (hole < 16384) hole = 16384;
  char *p = mmap(0, all, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0); memset(p, 1, all); double before = foot(), worst = 0, t = now(); int bad = 0;
  for (int i = 0; i < holes; i++) { double a = now(); bad += madvise(p + (i * step & ~(size_t)16383), hole, MADV_FREE_REUSABLE) != 0; a = now() - a; if (a > worst) worst = a; } double first = now() - t, after = foot(); t = now();
  for (int i = 0; i < holes; i++) madvise(p + (i * step & ~(size_t)16383), hole, MADV_FREE_REUSABLE); double again = now() - t; t = now();
  for (int i = 0; i < holes; i++) memset(p + (i * step & ~(size_t)16383), 2, hole); double writes = now() - t, back = foot(); t = now();
  for (int i = 0; i < holes; i++) madvise(p + (i * step & ~(size_t)16383), hole, MADV_FREE_REUSABLE); double third = now() - t;
  printf("  %4zu MB, %d holes of %zu KB: %.2f ms (the longest call %.3f, refused %d), again %.2f ms, written anew in %.2f ms, given back once more %.2f ms; footprint %.0f, %.0f, written %.0f, %.0f MB\n", mb, holes, hole >> 10, first, worst, bad, again, writes, third, before, after, back, foot()); munmap(p, all); } return 0; }
