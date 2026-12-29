// What it costs to give rows of pages in a large list back to Windows, by how large the list is and how many rows there are: DiscardVirtualMemory, VirtualAlloc(MEM_RESET) with and without VirtualUnlock, OfferVirtualMemory. And what stays in the working set.
#include <windows.h>
#include <psapi.h>
#include <stdio.h>
#include <string.h>
#pragma comment(lib, "psapi.lib")
static double now(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static double working(void) { PROCESS_MEMORY_COUNTERS c; GetProcessMemoryInfo(GetCurrentProcess(), &c, sizeof c); return c.WorkingSetSize / 1048576.0; }
typedef DWORD(WINAPI *One)(PVOID, SIZE_T); typedef DWORD(WINAPI *Two)(PVOID, SIZE_T, int);
static One discard, reclaim; static Two offer;
static void give(int how, char *at, size_t n) {
  if (how == 0) discard(at, n);
  if (how == 1) VirtualAlloc(at, n, MEM_RESET, PAGE_READWRITE);
  if (how == 2) { VirtualAlloc(at, n, MEM_RESET, PAGE_READWRITE); VirtualUnlock(at, n); }
  if (how == 3) offer(at, n, 1);
  if (how == 4) { MEMORY_BASIC_INFORMATION m; VirtualQuery(at, &m, sizeof m); }
  if (how == 5) VirtualUnlock(at, n);
}
int main(void) {
  HMODULE k = GetModuleHandleA("kernelbase.dll"); discard = (One)GetProcAddress(k, "DiscardVirtualMemory"); offer = (Two)GetProcAddress(k, "OfferVirtualMemory"); reclaim = (One)GetProcAddress(k, "ReclaimVirtualMemory");
  const char *names[] = { "DiscardVirtualMemory", "MEM_RESET", "MEM_RESET, VirtualUnlock", "OfferVirtualMemory", "VirtualQuery alone", "VirtualUnlock alone" };
  size_t sizes[] = { 16, 64, 256 }; int counts[] = { 1, 100, 1000 }; size_t row = 32768;
  for (int s = 0; s < 3; s++) for (int c = 0; c < 3; c++) for (int how = 0; how < 6; how++) {
    size_t size = sizes[s] << 20, step = size / counts[c] / 4096 * 4096; char *p = HeapAlloc(GetProcessHeap(), 0, size); if (!p) return 1;
    memset(p, 1, size); char *base = (char *)(((size_t)p + 4095) & ~(size_t)4095); double w0 = working(), t0 = now();
    for (int i = 0; i < counts[c]; i++) if (step >= row) give(how, base + i * step, row - 4096); else give(how, base + i * step, step > 8192 ? step - 8192 : 4096);
    double t1 = now(), w1 = working(); for (int i = 0; i < counts[c]; i++) if (step >= row) give(how, base + i * step, row - 4096); else give(how, base + i * step, step > 8192 ? step - 8192 : 4096);
    double t2 = now(); volatile char sum = 0; if (how != 3) for (int i = 0; i < counts[c]; i++) { char *q = base + i * step; for (size_t k = 0; k < row - 4096 && k < step; k += 4096) { q[k] = 1; sum += q[k]; } } double t3 = now();
    printf("%3zu MB, %4d rows, %-26s %8.2f ms, again %8.2f ms, writing there after that %6.2f ms, working set %.1f -> %.1f MB\n", sizes[s], counts[c], names[how], t1 - t0, t2 - t1, t3 - t2, w0, w1); fflush(stdout);
    HeapFree(GetProcessHeap(), 0, p);
  }
  // One row as large as nearly all of it.
  for (int how = 0; how < 6; how++) { size_t size = 256 << 20; char *p = HeapAlloc(GetProcessHeap(), 0, size); memset(p, 1, size); char *base = (char *)(((size_t)p + 4095) & ~(size_t)4095); double w0 = working(), t0 = now(); give(how, base, size - 8192); double t1 = now(), w1 = working(); give(how, base, size - 8192); double t2 = now();
    printf("256 MB in one row, %-26s %8.2f ms, again %8.2f ms, working set %.1f -> %.1f MB\n", names[how], t1 - t0, t2 - t1, w0, w1); fflush(stdout); HeapFree(GetProcessHeap(), 0, p); }
  return 0;
}
