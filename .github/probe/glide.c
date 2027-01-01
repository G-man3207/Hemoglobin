// glide.exe HOW X Y BEAT: moves the page under X,Y (notch: 12 turns of the wheel, each when the one before is over; wheel: 40 turns, one each 60 ms; pad: 220 small steps, one each 8 ms; self: F9, the page
// moves itself) and looks at each picture that the compositor of Windows finished meanwhile (Desktop Duplication): X,Y lies on the ruler of glide.html, whose rows say their number. BEAT: ms.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <d3d11.h>
#include <dxgi1_2.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dxguid.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "winmm.lib")
static double freq; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; static int X, Y; static double when[20000]; static double began, over_at; static int where[20000], count, missed, seen; static volatile int over;
static int look(int ms) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; D3D11_MAPPED_SUBRESOURCE map; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, ms, &about, &it); if (r) { if (r != DXGI_ERROR_WAIT_TIMEOUT) { printf("lost: %08lx\n", r); exit(1); } return 0; }
  if (about.LastPresentTime.QuadPart) { ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); D3D11_BOX box = { X, Y, 0, X + 1, Y + 1, 1 }; ID3D11DeviceContext_CopySubresourceRegion(hand, (ID3D11Resource *)part, 0, 0, 0, 0, (ID3D11Resource *)whole, 0, &box);
    if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { DWORD c = *(DWORD *)map.pData; ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0); if ((c & 255) == 90 && count < 20000) { when[count] = about.LastPresentTime.QuadPart / freq; where[count++] = (c >> 16 & 255) | (c >> 8 & 255) << 8; } }
    seen++; if (about.AccumulatedFrames > 1) missed += about.AccumulatedFrames - 1; ID3D11Texture2D_Release(whole); }
  IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies); return 1;
}
static void key(WORD k) { INPUT i = { 0 }; i.type = INPUT_KEYBOARD; i.ki.wVk = k; i.ki.wScan = MapVirtualKeyA(k, 0); SendInput(1, &i, sizeof i); i.ki.dwFlags = KEYEVENTF_KEYUP; SendInput(1, &i, sizeof i); }
static void turn(int by) { INPUT i = { 0 }; i.type = INPUT_MOUSE; i.mi.dwFlags = MOUSEEVENTF_WHEEL; i.mi.mouseData = (DWORD)by; SendInput(1, &i, sizeof i); }
static DWORD WINAPI move(void *w) {
  char how = *(char *)w; timeBeginPeriod(1); Sleep(120);
  if (how == 'n') for (int k = 0; k < 12; k++) { turn(-120); Sleep(650); } else if (how == 'w') for (int k = 0; k < 40; k++) { turn(-120); Sleep(60); } else if (how == 'p') { double t = now(); for (int k = 0; k < 220; k++) { turn(-24); while (now() < t + 8 * (k + 1)) Sleep(1); } } else { key(VK_F9); Sleep(2100); }
  Sleep(300); over = 1; return 0;
}
static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int n, char **all) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); SetPriorityClass(GetCurrentProcess(), HIGH_PRIORITY_CLASS); X = atoi(all[2]); Y = atoi(all[3]); double beat = atof(all[4]);
  IDXGIFactory1 *f; IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f);
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue;
    IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  D3D11_TEXTURE2D_DESC t = { 1, 1, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; if (r = ID3D11Device_CreateTexture2D(card, &t, 0, &part)) { printf("no memory: %08lx\n", r); return 1; }
  SetCursorPos(X + 300, Y); key(VK_F8); Sleep(700); while (look(150)); count = missed = seen = 0; began = now(); CreateThread(0, 0, move, all[1], 0, 0); while (!over) look(8); over_at = now();
  // Steps from one picture that moved to the next one; a rest of more than five beats is a pause between two movements and no fault.
  double *gaps = calloc(count + 1, 8), *ways = calloc(count + 1, 8), *odd = calloc(count + 1, 8), last = 0, sum = 0; int g = 0, u = 0, none = 0, beats = 0, back = 0, was = -1, before = 0, moved = 0, two = 0;
  FILE *out = fopen(all[5], "w"); for (int k = 0; k < count; k++) { fprintf(out, "%.2f %d\n", when[k] - when[0], where[k]); if (was < 0) { was = where[k]; last = when[k]; continue; } int s = where[k] - was; if (!s) continue; double gap = when[k] - last; was = where[k]; last = when[k]; moved++; if (s < 0) back++;
    if (gap > 5 * beat) { before = 0; continue; } int b = (int)floor(gap / beat + 0.5); if (b < 1) { b = 1; two++; } beats += b; none += b - 1; gaps[g++] = gap; sum += s; if (before) odd[u++] = 200.0 * abs(s - before) / (abs(s) + abs(before)); before = s; }
  fclose(out); if (g < 8) { printf("%s: nothing moved (%d pictures)\n", all[1], count); return 1; } qsort(gaps, g, 8, by); qsort(odd, u, 8, by);
  printf("%-5s %4d pictures that moved, %3d of %4d beats without one (%4.1f %%), %2d came twice in one beat, two neighbours differ by %3.0f %% (a tenth by %3.0f), %d back, %d px in all; from one to the next %.1f ms, nine tenths below %.1f, the longest %.1f; the screen got %d pictures in %.0f ms, %d of them unseen by the eye\n", all[1], moved, none, beats, 100.0 * none / beats, two, odd[u / 2], odd[u * 9 / 10], back, (int)sum, gaps[g / 2], gaps[g * 9 / 10], gaps[g - 1], seen + missed, over_at - began, missed); return 0;
}
