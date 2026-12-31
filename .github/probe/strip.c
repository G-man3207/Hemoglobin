// strip.exe HOW X Y WIDE HIGH BEAT FILE [FROMX FROMY TOX]: what the compositor of Windows shows of that part of the screen (Desktop Duplication) after an input: close (Ctrl+W), open (Ctrl+T), or drag (the mouse
// goes down at FROMX,FROMY, 4 pixels every 8 ms to TOX, rests half a second and lets go). When is the first picture in which something there is new, when the last, how many, and how long did it stand between them? BEAT: ms.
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
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; static int X, Y, W, H, FX, FY, TX; static double when[9000]; static int count, unseen; static unsigned long long was; static volatile double pressed, let_go; static volatile int over; static char how;
static int look(int ms) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; D3D11_MAPPED_SUBRESOURCE map; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, ms, &about, &it); if (r) { if (r != DXGI_ERROR_WAIT_TIMEOUT) { printf("lost: %08lx\n", r); exit(1); } return 0; }
  if (about.LastPresentTime.QuadPart) { ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); D3D11_BOX box = { X, Y, 0, X + W, Y + H, 1 }; ID3D11DeviceContext_CopySubresourceRegion(hand, (ID3D11Resource *)part, 0, 0, 0, 0, (ID3D11Resource *)whole, 0, &box);
    if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { unsigned long long h = 14695981039346656037ull; for (int y = 0; y < H; y++) { DWORD *p = (DWORD *)((BYTE *)map.pData + y * map.RowPitch); for (int x = 0; x < W; x++) h = (h ^ p[x]) * 1099511628211ull; }
      ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0); if (h != was) { was = h; if (count < 9000) when[count++] = about.LastPresentTime.QuadPart / freq; } }
    if (pressed && about.AccumulatedFrames > 1) unseen += about.AccumulatedFrames - 1; ID3D11Texture2D_Release(whole); }
  IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies); return 1;
}
static void key(WORD k, int up) { INPUT i = { 0 }; i.type = INPUT_KEYBOARD; i.ki.wVk = k; i.ki.wScan = MapVirtualKeyA(k, 0); i.ki.dwFlags = up ? KEYEVENTF_KEYUP : 0; SendInput(1, &i, sizeof i); }
static void button(DWORD what) { INPUT i = { 0 }; i.type = INPUT_MOUSE; i.mi.dwFlags = what; SendInput(1, &i, sizeof i); }
static DWORD WINAPI act(void *w) {
  timeBeginPeriod(1); Sleep(150);
  if (how == 'd') { SetCursorPos(FX, FY); button(MOUSEEVENTF_MOVE); Sleep(300); button(MOUSEEVENTF_LEFTDOWN); Sleep(60); double t = pressed = now(); int sign = TX < FX ? -1 : 1; for (int k = 1; 4 * k <= abs(TX - FX); k++) { SetCursorPos(FX + sign * 4 * k, FY + (k & 1)); button(MOUSEEVENTF_MOVE); while (now() < t + 8 * k) Sleep(1); } Sleep(500); let_go = now(); button(MOUSEEVENTF_LEFTUP); }
  else { key(VK_CONTROL, 0); Sleep(40); pressed = now(); key(how == 'c' ? 'W' : 'T', 0); key(how == 'c' ? 'W' : 'T', 1); key(VK_CONTROL, 1); }
  Sleep(900); over = 1; return 0;
}
static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static void tell(const char *what, double from, double to, double beat, FILE *out) {
  static double gaps[9000]; int g = 0, n = 0, none = 0; double first = -1, last = -1; for (int k = 0; k < count; k++) { if (when[k] < from || when[k] >= to) continue; fprintf(out, "%s %.2f\n", what, when[k] - from); if (first < 0) first = when[k]; else { gaps[g++] = when[k] - last; int b = (int)floor((when[k] - last) / beat + .5); if (b > 1) none += b - 1; } last = when[k]; n++; }
  if (!n) { printf("%s: nothing changed; ", what); return; } qsort(gaps, g, 8, by); printf("%s: first after %.1f ms, last after %.1f, %d pictures, %d beats without one, the middle one %.1f ms, the longest %.1f; ", what, first - from, last - from, n, none, g ? gaps[g / 2] : 0, g ? gaps[g - 1] : 0);
}
int main(int n, char **all) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); SetPriorityClass(GetCurrentProcess(), HIGH_PRIORITY_CLASS); how = all[1][0]; X = atoi(all[2]); Y = atoi(all[3]); W = atoi(all[4]); H = atoi(all[5]); double beat = atof(all[6]); if (n > 10) FX = atoi(all[8]), FY = atoi(all[9]), TX = atoi(all[10]);
  IDXGIFactory1 *f; IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f);
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue;
    IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  D3D11_TEXTURE2D_DESC t = { W, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; if (r = ID3D11Device_CreateTexture2D(card, &t, 0, &part)) { printf("no memory: %08lx\n", r); return 1; }
  for (int k = 0; k < 20 && look(100); k++); count = 0; CreateThread(0, 0, act, 0, 0, 0); while (!over) look(8);
  FILE *out = fopen(all[7], "w"); if (how == 'd') { tell("while it is dragged", pressed, let_go, beat, out); tell("let go", let_go, let_go + 900, beat, out); } else tell(how == 'c' ? "Ctrl+W" : "Ctrl+T", pressed, pressed + 900, beat, out); fclose(out); printf("%d unseen\n", unseen); return 0;
}
