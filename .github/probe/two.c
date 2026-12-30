// Two screens with different rates: a window that changes with each beat on the one and then on the other, and what each way to wait for the screen does meanwhile.
#include <windows.h>
#include <dwmapi.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "winmm.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
static double ms(LONGLONG t) { LARGE_INTEGER f; QueryPerformanceFrequency(&f); return t * 1000.0 / f.QuadPart; }
static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return ms(t.QuadPart); }
static int less(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
typedef struct { HDC dc; UINT adapter; LUID name; UINT source; } Open; typedef struct { UINT adapter, device, source; } Blank;
static LONG (WINAPI *open_one)(Open *), (WINAPI *blank)(const Blank *); static HWND w; static volatile int colour;
static LRESULT CALLBACK hears(HWND h, UINT m, WPARAM a, LPARAM b) { return DefWindowProcW(h, m, a, b); }
static void paint(void) { HDC dc = GetDC(w); HBRUSH b = CreateSolidBrush(RGB(colour++ * 8 & 255, 80, 80)); RECT r = { 0, 0, 400, 300 }; FillRect(dc, &r, b); DeleteObject(b); ReleaseDC(w, dc); GdiFlush(); MSG m; while (PeekMessageW(&m, 0, 0, 0, 1)) DispatchMessageW(&m); }
static void measure(const char *name, int how, Blank *screen) {
  static double woke[500], gap[500]; int n = 300; LONG r = 0; timeBeginPeriod(1);
  for (int i = 0; i < n; i++) { if (how == 0) r = DwmFlush(); else r = blank(screen); if (r) Sleep(5); woke[i] = now(); paint(); }
  timeEndPeriod(1); for (int i = 1; i < n; i++) gap[i - 1] = woke[i] - woke[i - 1]; double all = woke[n - 1] - woke[0]; qsort(gap, n - 1, sizeof *gap, less);
  printf("    %-22s (%08lx) %6.2f a second; between two: least %5.2f, median %5.2f, nine of ten %5.2f, most %6.2f ms\n", name, r, (n - 1) * 1000 / all, gap[0], gap[n / 2], gap[n * 9 / 10], gap[n - 2]);
}
static void row(void) {
  static double at[200]; double every = 0; int n = 0; for (int i = 0; i < 200; i++) { DWM_TIMING_INFO x = { sizeof x }; if (DwmGetCompositionTimingInfo(0, &x)) break; every = ms(x.qpcRefreshPeriod); double t = ms(x.qpcVBlank); if (!n || t != at[n - 1]) at[n++] = t; paint(); Sleep(9); }
  double off = 0; for (int i = 1; i < n; i++) { double d = at[i] - at[0], o = fabs(d - round(d / every) * every); if (o > off) off = o; }
  printf("    Windows tells a row of %.3f ms (%.2f a second), %d different beats in 200 looks, at most %.2f ms beside the row\n", every, 1000 / every, n, off);
}
static BOOL CALLBACK each(HMONITOR m, HDC dc, LPRECT r, LPARAM x) {
  MONITORINFOEXW i = { { sizeof i } }; GetMonitorInfoW(m, (MONITORINFO *)&i); DEVMODEW d = { 0 }; d.dmSize = sizeof d; EnumDisplaySettingsW(i.szDevice, ENUM_CURRENT_SETTINGS, &d);
  Open o = { CreateDCW(L"DISPLAY", i.szDevice, 0, 0) }; LONG got = open_one(&o); Blank screen = { o.adapter, 0, o.source };
  SetWindowPos(w, HWND_TOPMOST, i.rcMonitor.left + 200, i.rcMonitor.top + 150, 400, 300, SWP_SHOWWINDOW); paint(); Sleep(1500);
  printf("  the window on %ls%s, %ldx%ld, %lu a second by its settings (opened %08lx, source %u):\n", i.szDevice, i.dwFlags & 1 ? " (first)" : "", i.rcMonitor.right - i.rcMonitor.left, i.rcMonitor.bottom - i.rcMonitor.top, d.dmDisplayFrequency, got, o.source);
  row(); measure("DwmFlush", 0, 0); measure("the blank of the screen", 1, &screen); return 1;
}
int main(void) {
  SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2); HMODULE gdi = LoadLibraryW(L"gdi32.dll"); open_one = (void *)GetProcAddress(gdi, "D3DKMTOpenAdapterFromHdc"); blank = (void *)GetProcAddress(gdi, "D3DKMTWaitForVerticalBlankEvent");
  WNDCLASSW c = { 0 }; c.lpfnWndProc = hears; c.lpszClassName = L"Two"; c.hInstance = GetModuleHandleW(0); RegisterClassW(&c); w = CreateWindowExW(WS_EX_TOPMOST | WS_EX_NOACTIVATE, L"Two", L"Two", WS_POPUP, 0, 0, 400, 300, 0, 0, c.hInstance, 0);
  EnumDisplayMonitors(0, 0, each, 0); return 0;
}
