// When the compositor of Windows reads a window that is drawn with BitBlt: a window gets a new plain colour so many milliseconds after each beat of the screen, in one BitBlt, and each picture
// that the compositor made is taken by the Desktop Duplication of DXGI, which doesn't hold it up as a photograph with GDI does. One with two colours was read while it was written.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <d3d11.h>
#include <dxgi1_2.h>
#include <dwmapi.h>
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "winmm.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "dxguid.lib")
typedef struct { double begin, end; LONGLONG beat; DWORD colour; } Drawn;
typedef struct { double at; DWORD top, bottom; int row; } Seen;
static Drawn drawn[20000]; static Seen seen[20000]; static volatile LONG made, looks; static volatile int ends; static int W, H, parts; static HWND win; static double phase, every, zero, freq;
static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static LONGLONG beat_of(double t) { return (LONGLONG)floor((t - zero) / every); }
static int less(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static double part(double *x, int n, double p) { if (!n) return 0; qsort(x, n, sizeof *x, less); int i = (int)(n * p); return x[i < n ? i : n - 1]; }
// The row of beats goes on from here, and where the compositor's own work begins in it.
static double grid(void) { DWM_TIMING_INFO x = { sizeof x }; DwmGetCompositionTimingInfo(0, &x); every = x.qpcRefreshPeriod / freq; zero = x.qpcVBlank / freq; double c = (x.qpcCompose / freq - zero) / every; return (c - floor(c)) * every; }
static DWORD WINAPI draw(void *no) {
  timeBeginPeriod(1); SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_TIME_CRITICAL);
  BITMAPINFO how = { { sizeof how.bmiHeader, W, -H, 1, 32 } }; DWORD *bits; HDC dc = CreateCompatibleDC(0); SelectObject(dc, CreateDIBSection(dc, &how, 0, (void **)&bits, 0, 0)); LONGLONG last = 0;
  for (DWORD n = 1; !ends && made < 19999; n++) {
    DWORD c = 0xff000000 | (n * 0x355197 & 0xffffff); for (int i = 0; i < W * H; i++) bits[i] = c;
    LONGLONG b; if (phase < 0) { DwmFlush(); b = beat_of(now()); } else {
      // A beat may come some ms sooner or later than the row says: Windows tells again each time.
      double old = zero; grid(); double shift = (zero - old) / every; last -= (LONGLONG)floor(shift + 0.5); b = beat_of(now() - phase) + 1; if (b <= last) b = last + 1; double due = zero + b * every + phase, left; while ((left = due - now()) > 0) if (left > 2.5) Sleep(1); else YieldProcessor(); last = b; }
    Drawn d; d.colour = c; d.beat = b; d.begin = now(); HDC to = GetDC(win);
    if (parts == 1) BitBlt(to, 0, 0, W, H, dc, 0, 0, SRCCOPY); else for (int k = 0; k < parts; k++) BitBlt(to, 0, H * k / parts, W, H * (k + 1) / parts - H * k / parts, dc, 0, H * k / parts, SRCCOPY);
    ReleaseDC(win, to); GdiFlush(); d.end = now(); drawn[made] = d; InterlockedIncrement(&made);
  }
  timeEndPeriod(1); return 0;
}
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *column;
static HRESULT begin(void) {
  IDXGIFactory1 *f; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f); if (r) return r; IDXGIAdapter1 *a; r = DXGI_ERROR_NOT_FOUND;
  for (UINT i = 0; IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) { DXGI_ADAPTER_DESC1 about; IDXGIAdapter1_GetDesc1(a, &about); IDXGIOutput *o; for (UINT j = 0; IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); printf("  %ls: %ls at %ld,%ld to %ld,%ld%s\n", about.Description, d.DeviceName, d.DesktopCoordinates.left, d.DesktopCoordinates.top, d.DesktopCoordinates.right, d.DesktopCoordinates.bottom, d.AttachedToDesktop ? "" : ", off");
    if (copies || !d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue; IDXGIOutput1 *one; r = IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); if (r) continue;
    r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (r) { printf("  no device: %08lx\n", r); continue; } r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); if (r) printf("  no duplication: %08lx\n", r); } }
  if (copies) { DXGI_OUTDUPL_DESC d; IDXGIOutputDuplication_GetDesc(copies, &d); D3D11_TEXTURE2D_DESC t = { 1, H, 1, 1, d.ModeDesc.Format, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; r = ID3D11Device_CreateTexture2D(card, &t, 0, &column); printf("  %ux%u, %u/%u a second, format %d%s\n", d.ModeDesc.Width, d.ModeDesc.Height, d.ModeDesc.RefreshRate.Numerator, d.ModeDesc.RefreshRate.Denominator, d.ModeDesc.Format, d.DesktopImageInSystemMemory ? ", in the memory of the computer" : ""); }
  return r;
}
static int look(double until) {
  int n = 0; looks = 0;
  while (now() < until) {
    DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, 50, &about, &it); MSG m; while (PeekMessageW(&m, 0, 0, 0, PM_REMOVE)) DispatchMessageW(&m);
    if (r == DXGI_ERROR_WAIT_TIMEOUT) continue; if (r) { printf("  lost: %08lx\n", r); break; }
    if (about.LastPresentTime.QuadPart && n < 19999) {
      ID3D11Texture2D *all; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&all); D3D11_BOX box = { 10 + W / 2, 10, 0, 11 + W / 2, 10 + H, 1 }; ID3D11DeviceContext_CopySubresourceRegion(hand, (ID3D11Resource *)column, 0, 0, 0, 0, (ID3D11Resource *)all, 0, &box); D3D11_MAPPED_SUBRESOURCE map;
      if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)column, 0, D3D11_MAP_READ, 0, &map)) { Seen s = { about.LastPresentTime.QuadPart / freq, 0, 0, -1 }; char *p = map.pData; s.top = *(DWORD *)p | 0xff000000; s.bottom = *(DWORD *)(p + (H - 1) * (size_t)map.RowPitch) | 0xff000000; for (int y = 1; y < H && s.row < 0; y++) if ((*(DWORD *)(p + y * (size_t)map.RowPitch) | 0xff000000) != s.top) s.row = y; seen[n++] = s; ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)column, 0); looks++; }
      ID3D11Texture2D_Release(all);
    }
    IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies);
  }
  return n;
}
static int which(DWORD colour) { for (int i = made - 1; i >= 0; i--) if (drawn[i].colour == colour) return i; return -1; }
static void run(double ms, int seconds) {
  phase = ms; made = 0; ends = 0; grid(); HANDLE t = CreateThread(0, 0, draw, 0, 0, 0); Sleep(200); int n = look(now() + seconds * 1000); ends = 1; WaitForSingleObject(t, INFINITE);
  static double at[20000], took[20000], sooner[20000], later[20000]; int torn = 0, late[4] = { 0 }, known = 0, a = 0, b = 0, rows = 0; double z = zero;
  for (int i = 0; i < n; i++) {
    int top = which(seen[i].top), low = which(seen[i].bottom); if (top < 0 || low < 0) continue; at[known++] = fmod(fmod(seen[i].at - z, every) + every, every);
    if (seen[i].row >= 0) { torn++; rows += seen[i].row; continue; }
    // It was read after this one was drawn and before the next one was.
    int beats = (int)(beat_of(seen[i].at) - beat_of(drawn[top].end)); late[beats < 0 ? 3 : beats > 2 ? 2 : beats]++; sooner[a++] = seen[i].at - drawn[top].end; if (top + 1 < made) later[b++] = seen[i].at - drawn[top + 1].begin;
  }
  for (int i = 0; i < made; i++) took[i] = drawn[i].end - drawn[i].begin; char who[40]; if (ms < 0) strcpy(who, "after DwmFlush"); else sprintf(who, "%4.1f ms after the beat", ms);
  double drew = made; printf("  %-22s %4d drawn, %4d pictures, %3d torn (%.1f %%)%s; the picture is out %4.1f ms after a beat (a tenth %4.1f, nine %4.1f), drawn %4.1f ms before (at least %4.1f), the next one began %5.1f ms before or after that (at most %4.1f); in the same beat %d, one later %d, more %d; one copy %.2f ms\n", who, (int)drew, known, torn, known ? 100.0 * torn / known : 0, torn ? "" : "", part(at, known, .5), part(at, known, .1), part(at, known, .9), part(sooner, a, .5), part(sooner, a, .02), part(later, b, .5), part(later, b, .98), late[0], late[1], late[2], part(took, made, .5)); fflush(stdout);
}
int main(int n, char **all) {
  LARGE_INTEGER f; QueryPerformanceFrequency(&f); freq = f.QuadPart / 1000.0; SetProcessDPIAware(); W = atoi(all[1]); H = atoi(all[2]); parts = n > 3 ? atoi(all[3]) : 1; timeBeginPeriod(1);
  WNDCLASSW kind = { 0, DefWindowProcW, 0, 0, GetModuleHandleW(0), 0, 0, 0, 0, L"tears" }; RegisterClassW(&kind); win = CreateWindowExW(WS_EX_TOPMOST | WS_EX_TOOLWINDOW, L"tears", L"", WS_POPUP | WS_VISIBLE, 10, 10, W, H, 0, 0, kind.hInstance, 0);
  HRESULT r = begin(); if (r) { printf("no pictures of the screen: %08lx\n", r); return 1; } double c = grid(); printf("  a window of %dx%d, a beat of %.2f ms, the compositor says that it works %.2f ms after one\n", W, H, every, c);
  run(-1, 4); for (double p = 0; p < every - .3; p += every / 14) run(p, 4); return 0;
}
