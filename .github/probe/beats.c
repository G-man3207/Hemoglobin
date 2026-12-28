// How even the beats of the screen are on Windows: by when a thread wakes after DwmFlush, and by what DwmGetCompositionTimingInfo says of the last one. With "busy" half of the processors work beside it.
#include <windows.h>
#include <dwmapi.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "winmm.lib")
#pragma comment(lib, "user32.lib")
static double ms(LONGLONG t) { LARGE_INTEGER f; QueryPerformanceFrequency(&f); return t * 1000.0 / f.QuadPart; }
static int less(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static volatile int stop;
static DWORD WINAPI work(void *x) { volatile double y = 1; while (!stop) { for (int i = 0; i < 2000000; i++) y = y * 1.0000001 + 1e-9; Sleep(2); } return 0; }
static void say(const char *name, double *at, int n, double every) {
  static double gap[2000]; int m = 0; for (int i = 1; i < n; i++) gap[m++] = at[i] - at[i - 1];
  // How far each is from an even row through all of them.
  static double off[2000]; double a = 0; for (int i = 0; i < n; i++) { double k = round((at[i] - at[0]) / every); off[i] = at[i] - at[0] - k * every; a += off[i]; } a /= n; for (int i = 0; i < n; i++) off[i] = fabs(off[i] - a);
  qsort(gap, m, sizeof *gap, less); qsort(off, n, sizeof *off, less);
  int odd = 0; for (int i = 0; i < m; i++) odd += gap[i] < every * .85 || gap[i] > every * 1.15;
  printf("  %-26s between two: least %5.2f, median %5.2f, nine of ten %5.2f, most %6.2f ms; more than 15 %% off: %d of %d; beside an even row: median %.2f, nine of ten %.2f ms\n", name, gap[0], gap[m / 2], gap[m * 9 / 10], gap[m - 1], odd, m, off[n / 2], off[n * 9 / 10]);
}
// The clock of the compositor, since Windows 11 (build 22000): https://learn.microsoft.com/windows/win32/api/dcomp/nf-dcomp-dcompositionwaitforcompositorclock
static DWORD (WINAPI *compositor)(UINT, const HANDLE *, DWORD);
// The blank of one screen, by the kernel's part for graphics: https://learn.microsoft.com/windows-hardware/drivers/ddi/d3dkmthk/nf-d3dkmthk-d3dkmtwaitforverticalblankevent
typedef struct { HDC dc; UINT adapter; LUID name; UINT source; } Open; typedef struct { UINT adapter, device, source; } Blank;
static LONG (WINAPI *open_one)(Open *), (WINAPI *blank)(const Blank *); static Blank screen;
// Without DwmFlush: by a timer that is exact without the fine clock, until the next beat that Windows tells of.
static void await_next(void) {
  static HANDLE timer; if (!timer) timer = CreateWaitableTimerExW(0, 0, 2, TIMER_ALL_ACCESS);
  DWM_TIMING_INFO x = { sizeof x }; LARGE_INTEGER t, f, d; DwmGetCompositionTimingInfo(0, &x); QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f);
  LONGLONG every = x.qpcRefreshPeriod, left = ((LONGLONG)x.qpcVBlank - t.QuadPart) % every; if (left <= 0) left += every;
  d.QuadPart = -(left * 10000000 / f.QuadPart + 1); SetWaitableTimer(timer, &d, 0, 0, 0, 0); WaitForSingleObject(timer, INFINITE);
}
static void run(const char *name, int fine) {
  static double woke[2000], beat[2000], ago[2000]; int n = 400; double every = 0; if (fine == 1) timeBeginPeriod(1);
  for (int i = 0; i < n; i++) {
    if (fine == 2) timeBeginPeriod(1);
    HRESULT r = S_OK; if (fine == 3) await_next(); else if (fine == 4) r = compositor(0, 0, 200); else if (fine == 5) { r = blank(&screen); if (r) Sleep(1); } else r = DwmFlush();
    if (fine == 2) timeEndPeriod(1);
    LARGE_INTEGER t; QueryPerformanceCounter(&t); DWM_TIMING_INFO x = { sizeof x }; HRESULT q = DwmGetCompositionTimingInfo(0, &x);
    if (i == 0) printf("%s: DwmFlush %08lx, timing %08lx, %u/%u a second, a period of %.3f ms\n", name, r, q, x.rateRefresh.uiNumerator, x.rateRefresh.uiDenominator, ms(x.qpcRefreshPeriod));
    every = ms(x.qpcRefreshPeriod); woke[i] = ms(t.QuadPart); beat[i] = ms(x.qpcVBlank); ago[i] = woke[i] - beat[i];
  }
  if (fine == 1) timeEndPeriod(1);
  say("by when it woke", woke, n, every); say("by what Windows says", beat, n, every); qsort(ago, n, sizeof *ago, less);
  printf("  the last one was this long ago when it woke: least %.2f, median %.2f, nine of ten %.2f, most %.2f ms\n", ago[0], ago[n / 2], ago[n * 9 / 10], ago[n - 1]);
}
int main(void) {
  HMODULE dcomp = LoadLibraryW(L"dcomp.dll"), gdi = LoadLibraryW(L"gdi32.dll"); compositor = (void *)GetProcAddress(dcomp, "DCompositionWaitForCompositorClock"); open_one = (void *)GetProcAddress(gdi, "D3DKMTOpenAdapterFromHdc"); blank = (void *)GetProcAddress(gdi, "D3DKMTWaitForVerticalBlankEvent");
  Open o = { GetDC(0) }; LONG got = open_one ? open_one(&o) : -1; screen.adapter = o.adapter; screen.source = o.source; printf("the clock of the compositor: %s; the blank of a screen: %s, opened %08lx, screen %u\n", compositor ? "there" : "not there", blank ? "there" : "not there", got, o.source);
  run("at rest", 0); run("at rest, the fine clock", 1); run("at rest, the fine clock for each", 2); run("at rest, a timer", 3); if (compositor) run("at rest, the clock of the compositor", 4); if (blank) run("at rest, the blank of the screen", 5); SYSTEM_INFO s; GetSystemInfo(&s); for (DWORD i = 0; i < s.dwNumberOfProcessors / 2; i++) CreateThread(0, 0, work, 0, 0, 0);
  run("busy", 0); run("busy, the fine clock", 1); run("busy, the fine clock for each", 2); run("busy, a timer", 3); if (compositor) run("busy, the clock of the compositor", 4); if (blank) run("busy, the blank of the screen", 5); stop = 1;
}
