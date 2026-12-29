// armed.exe HOW TIMES: a plain window that draws with BitBlt, as ours does, at any moment between two beats of the screen. Says how long after the drawing the compositor of Windows shows it (Desktop Duplication of DXGI), and what the compositor
// took of the processor. From rest it needs one beat to wake up and composes with the next. HOW says what else goes on: rest (nothing), touch (one pixel 1.5 ms before the drawing, from where the time counts, as if a key came then), notouch (the
// same without that pixel), flush (another thread waits for the compositor all the time, by DwmFlush), blank (by the kernel's beats of the screen), clock (by DCompositionWaitForCompositorClock), pixel (draws one pixel with each beat), after N (the
// drawing comes N beats after another one), once (as touch, but another thread waits for the compositor once in place of the pixel), sleepy (as flush, while the clock of Windows is slow), xtouch (another thread waits for the compositor for a second
// from then on, as ours would), late (it waits once, right after the drawing), itself (the thread that draws does, right after), Both (before and after), mouse, wheel, move and key (that input comes first, by SendInput, over another part of the window, and nothing more), Mouse, Wheel, Move and Key (the same, and another thread waits for the compositor once right after the drawing). The third number then: so many tenths of a millisecond after the key it draws, 15 if there is none.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <d3d11.h>
#include <dxgi1_2.h>
#include <dwmapi.h>
#include <tlhelp32.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dxguid.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "winmm.lib")
#pragma comment(lib, "advapi32.lib")
static double freq; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; enum { W = 64, H = 32, X = 300, Y = 300 }; static DWORD is, was; static double beat; static volatile LONG goes, turns;
static double look(int ms) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; double at = 0; D3D11_MAPPED_SUBRESOURCE map; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, ms, &about, &it); if (r) { if (r != DXGI_ERROR_WAIT_TIMEOUT) { printf("lost: %08lx\n", r); exit(1); } return 0; }
  if (about.LastPresentTime.QuadPart) { ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); D3D11_BOX box = { X + 50, Y + 50, 0, X + 50 + W, Y + 50 + H, 1 }; ID3D11DeviceContext_CopySubresourceRegion(hand, (ID3D11Resource *)part, 0, 0, 0, 0, (ID3D11Resource *)whole, 0, &box);
    if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { is = *(DWORD *)((char *)map.pData + 16 * map.RowPitch + 128) & 0xFFFFFF; ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0); }
    at = about.LastPresentTime.QuadPart / freq; ID3D11Texture2D_Release(whole); }
  IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies); return at;
}
static HWND win; static HDC own; static DWORD *bits; static LRESULT CALLBACK proc(HWND w, UINT m, WPARAM a, LPARAM b) { return DefWindowProcA(w, m, a, b); }
static void draw(int x, int y, int w, int h, DWORD c) { for (int i = 0; i < w * h; i++) bits[i] = c; HDC d = GetDC(win); BITMAPINFO b = { { 40, w, -h, 1, 32 } }; SetDIBitsToDevice(d, x, y, w, h, 0, 0, 0, h, bits, &b, 0); ReleaseDC(win, d); GdiFlush(); }
typedef LONG (WINAPI *Kernel)(void *); typedef struct { UINT card; UINT device; UINT which; } Wait; typedef struct { WCHAR name[32]; UINT card; LUID luid; UINT which; } Open; typedef DWORD (WINAPI *Clock)(UINT, const HANDLE *, DWORD);
static DWORD WINAPI keep(void *how) {
  HMODULE g = LoadLibraryA("gdi32.dll"), c = LoadLibraryA("dcomp.dll"); Kernel wait = (Kernel)GetProcAddress(g, "D3DKMTWaitForVerticalBlankEvent"), open = (Kernel)GetProcAddress(g, "D3DKMTOpenAdapterFromGdiDisplayName"); Clock clock = c ? (Clock)GetProcAddress(c, "DCompositionWaitForCompositorClock") : 0;
  Open o = { 0 }; DISPLAY_DEVICEW d = { sizeof d }; for (int i = 0; EnumDisplayDevicesW(0, i, &d, 0); i++) if (d.StateFlags & DISPLAY_DEVICE_PRIMARY_DEVICE) { wcscpy(o.name, d.DeviceName); break; } if (*(char *)how == 'b') open(&o); Wait w = { o.card, 0, o.which }; DWORD tick = 0;
  if (*(char *)how == 'c' && !clock) { printf("no such clock here\n"); exit(0); } SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_HIGHEST);
  while (goes) { turns++; switch (*(char *)how) { case 'f': DwmFlush(); break; case 'b': if (wait(&w)) Sleep(5); break; case 'c': clock(0, 0, 100); break; case 'p': { HDC h = GetDC(win); SetPixelV(h, 1, 1, tick++ & 1 ? 0x101010 : 0x111111); ReleaseDC(win, h); GdiFlush(); DwmFlush(); } } }
  return 0;
}
static HANDLE bell; static volatile double lasts; static DWORD WINAPI wake(void *x) { SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_HIGHEST); while (goes) { if (WaitForSingleObject(bell, 200)) continue; do { DwmFlush(); turns++; } while (now() < lasts); } return 0; }
// An input as a hand makes it. The window takes no focus, so keys go to whoever has it: one that does nothing there.
static void input(char what, int k) { INPUT i = { 0 }; if (what == 'k') { i.type = INPUT_KEYBOARD; i.ki.wVk = VK_F24; i.ki.dwFlags = k & 1 ? KEYEVENTF_KEYUP : 0; } else { i.type = INPUT_MOUSE; if (what == 'w') { i.mi.dwFlags = MOUSEEVENTF_WHEEL; i.mi.mouseData = k & 1 ? 120 : (DWORD)-120; } else if (what == 'v') { i.mi.dwFlags = MOUSEEVENTF_MOVE; i.mi.dx = k & 1 ? 3 : -3; } else i.mi.dwFlags = k & 1 ? MOUSEEVENTF_LEFTUP : MOUSEEVENTF_LEFTDOWN; } SendInput(1, &i, sizeof i); }
static double took(void) { HANDLE s = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0); PROCESSENTRY32 e = { sizeof e }; double ms = 0; for (BOOL k = Process32First(s, &e); k; k = Process32Next(s, &e)) if (!_stricmp(e.szExeFile, "dwm.exe")) { HANDLE p = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, 0, e.th32ProcessID); FILETIME a, b, c, d;
  if (p && GetProcessTimes(p, &a, &b, &c, &d)) ms += (((ULONGLONG)c.dwHighDateTime << 32 | c.dwLowDateTime) + ((ULONGLONG)d.dwHighDateTime << 32 | d.dwLowDateTime)) / 1e4; if (p) CloseHandle(p); } CloseHandle(s); return ms; }
static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static void until(double t) { while (now() < t) { MSG m; while (PeekMessageA(&m, 0, 0, 0, PM_REMOVE)) DispatchMessageA(&m); if (t - now() > 3) look(1); else YieldProcessor(); } }
int main(int n, char **all) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); SetPriorityClass(GetCurrentProcess(), HIGH_PRIORITY_CLASS); char *how = all[1], which = 0; int wakes = 0; if (*how != 's') timeBeginPeriod(1); { char *names[] = { "mouse", "wheel", "move", "key" }; for (int i = 0; i < 4; i++) if (!_stricmp(how, names[i])) { which = "mwvk"[i]; wakes = *how < 'a'; how = wakes ? "l" : "notouch"; } } printf("  %-6s", all[1]); int times = atoi(all[2]), beats = n > 3 ? atoi(all[3]) : 0, count = 0, lost = 0; double *l = calloc(times, 8);
  { HANDLE t; TOKEN_PRIVILEGES p = { 1 }; if (OpenProcessToken(GetCurrentProcess(), TOKEN_ADJUST_PRIVILEGES, &t) && LookupPrivilegeValueA(0, "SeDebugPrivilege", &p.Privileges[0].Luid)) { p.Privileges[0].Attributes = SE_PRIVILEGE_ENABLED; AdjustTokenPrivileges(t, 0, &p, 0, 0, 0); } }
  IDXGIFactory1 *f; IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f);
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue;
    IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; } D3D11_TEXTURE2D_DESC t = { W, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; ID3D11Device_CreateTexture2D(card, &t, 0, &part);
  WNDCLASSA c = { 0, proc, 0, 0, GetModuleHandleA(0), 0, LoadCursorA(0, IDC_ARROW), GetStockObject(BLACK_BRUSH), 0, "armed" }; RegisterClassA(&c); win = CreateWindowExA(WS_EX_TOPMOST | WS_EX_NOACTIVATE, "armed", "", WS_POPUP | WS_VISIBLE, X, Y, 400, 300, 0, 0, c.hInstance, 0); bits = calloc(400 * 300, 4); UpdateWindow(win); if (which) SetCursorPos(X + 300, Y + 200); Sleep(500); while (look(100));
  DwmFlush(); double b0 = now(); for (int i = 0; i < 60; i++) DwmFlush(); beat = (now() - b0) / 60; goes = 1; bell = CreateEventA(0, 0, 0, 0); HANDLE other = strchr("fbcps", *how) ? CreateThread(0, 0, keep, *how == 's' ? "flush" : how, 0, 0) : strchr("oxlB", *how) ? CreateThread(0, 0, wake, 0, 0, 0) : 0; srand(5); double began = now(), used = took(); LONG t0 = turns;
  for (int k = 0; k < times; k++) {
    double start = now() + 170 + rand() % 90 + (rand() % 1000) / 1000.0; until(start); DWORD want = 0x203040 + (k * 0x050709 & 0x7F7F7F); double from = now(), seen = 0; if (which) input(which, k);
    if (*how == 't') draw(2, 2, 1, 1, 0x202020 + (k & 1)); if (strchr("oxB", *how)) { lasts = *how == 'x' ? from + 1000 : 0; SetEvent(bell); } if (strchr("tnoxliB", *how)) { double p = from + (beats ? beats / 10.0 : 1.5); while (now() < p) YieldProcessor(); }
    if (*how == 'a') { draw(200, 200, 4, 4, 0x202020 + (k & 1)); until(from + beats * beat); from = now(); }
    draw(50, 50, W, H, want); if (strchr("lB", *how)) SetEvent(bell); if (*how == 'i') DwmFlush(); DWORD w = want & 0xFFFFFF; while (!seen && now() - from < 400) { double at = look(8); if (at && is == w) seen = at; } if (seen) l[count++] = seen - from; else lost++;
  }
  double s = (now() - began) / 1000, d = took() - used; goes = 0; if (!count) { printf("%s: nothing seen\n", how); return 1; } qsort(l, count, 8, by); double sum = 0; for (int i = 0; i < count; i++) sum += l[i];
  printf("  %-8s %d beats of %.2f ms: shown after %6.2f ms in the middle (%.2f beats), %.2f on average, a tenth below %.2f, nine tenths below %.2f (%d, %d lost); the compositor took %.1f ms of the processor a second; the other thread %.0f turns a second\n", how, beats, beat, l[count / 2], l[count / 2] / beat, sum / count, l[count / 10], l[count * 9 / 10], count, lost, d / s, (turns - t0) / s);
  if (other) WaitForSingleObject(other, 300); return 0;
}
