// How long a wait of 5 ms takes on Windows, by when a thread asks for the clock that ticks 1,000 times a second: always, for each wait alone, or never.
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "winmm.lib")
static double now(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static int less(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static HANDLE never, rings, asks;
// Rings some 9 ms after it was asked, as the screen does, by a timer that has nothing to do with that clock.
static DWORD WINAPI bell(void *x) {
  HANDLE t = CreateWaitableTimerExW(0, 0, 2, TIMER_ALL_ACCESS);
  for (;;) { LARGE_INTEGER d; WaitForSingleObject(asks, INFINITE); d.QuadPart = -90000; SetWaitableTimer(t, &d, 0, 0, 0, 0); WaitForSingleObject(t, INFINITE); SetEvent(rings); }
}
static void run(const char *name, int how, int between) {
  static double took[400]; int n = 400;
  if (how == 1) timeBeginPeriod(1);
  Sleep(100);
  for (int i = 0; i < n; i++) {
    if (between) { SetEvent(asks); WaitForSingleObject(rings, INFINITE); }
    if (how == 2) timeBeginPeriod(1);
    double t = now(); WaitForSingleObject(never, 5); took[i] = now() - t;
    if (how == 2) timeEndPeriod(1);
  }
  if (how == 1) timeEndPeriod(1);
  qsort(took, n, sizeof *took, less);
  int late = 0; for (int i = 0; i < n; i++) late += took[i] > 8;
  printf("%-34s %-28s median %5.1f ms, nine of ten %5.1f, most %5.1f; more than 3 ms late: %d of %d\n", name, between ? "9 ms of other waiting between" : "one after the other", took[n / 2], took[n * 9 / 10], took[n - 1], late, n);
}
int main(void) {
  never = CreateEventW(0, 0, 0, 0); rings = CreateEventW(0, 0, 0, 0); asks = CreateEventW(0, 0, 0, 0); CreateThread(0, 0, bell, 0, 0, 0);
  for (int round = 0; round < 2; round++) for (int between = 0; between < 2; between++) { run("never", 0, between); run("always", 1, between); run("for each wait alone", 2, between); }
}
