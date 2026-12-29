// What HeapCompact costs, by how many small blocks a heap has and how many of them are free: what our pages call when they come to rest (std.mem.trim_heap).
#include <windows.h>
#include <psapi.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <malloc.h>
#pragma comment(lib, "psapi.lib")
static double now(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static double working(void) { PROCESS_MEMORY_COUNTERS c; GetProcessMemoryInfo(GetCurrentProcess(), &c, sizeof c); return c.WorkingSetSize / 1048576.0; }
int main(void) {
  int counts[] = { 100000, 400000, 1600000 }; 
  for (int c = 0; c < 3; c++) for (int part = 0; part < 3; part++) {
    int n = counts[c]; void **all = malloc(n * sizeof *all); unsigned r = 7; double t0 = now();
    for (int i = 0; i < n; i++) { r = r * 1103515245 + 12345; size_t s = 16 + (r >> 16) % ((r >> 8) % 8 == 0 ? 2000 : 200); all[i] = _aligned_malloc(s, 16); memset(all[i], 1, s); }
    double t1 = now(), w0 = working(); HeapCompact(GetProcessHeap(), 0); double t2 = now();
    // One of two, nine of ten, or all of the second half go.
    for (int i = 0; i < n; i++) if (part == 0 ? i % 2 : part == 1 ? i % 10 : i > n / 2) { _aligned_free(all[i]); all[i] = 0; }
    double t3 = now(), w1 = working(); HeapCompact(GetProcessHeap(), 0); double t4 = now(), w2 = working(); HeapCompact(GetProcessHeap(), 0); double t5 = now();
    printf("%7d blocks, %s go: HeapCompact with all of them %7.2f ms, right after %7.2f ms, again %7.2f ms; working set %.0f -> %.0f -> %.0f MB (making them %.0f ms, freeing %.0f ms)\n", n, part == 0 ? "1 of 2 " : part == 1 ? "9 of 10" : "half   ", t2 - t1, t4 - t3, t5 - t4, w0, w1, w2, t1 - t0, t3 - t2); fflush(stdout);
    for (int i = 0; i < n; i++) if (all[i]) _aligned_free(all[i]); free(all); HeapCompact(GetProcessHeap(), 0);
  }
  return 0;
}
