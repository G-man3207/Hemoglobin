// film.exe MS PREFIX key ctrl+shift+s | move X Y | click X Y | drag X Y TOX TOY | run COMMAND: every picture that the compositor of Windows shows of the first screen (Desktop Duplication) from the input on, for so many ms, half as large, as PREFIX-NN-MS.bmp.
// A drag goes 6 pixels every 8 ms, rests 300 ms and lets go; its pictures count from the press.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <d3d11.h>
#include <dxgi1_2.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dxguid.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "winmm.lib")
#define MOST 90
static double freq; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; static int W, H, missed; static BYTE *kept[MOST]; static double when[MOST]; static int count; static volatile double pressed; static char **all; static int many;
static int look(int ms, int keep) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; D3D11_MAPPED_SUBRESOURCE map; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, ms, &about, &it); if (r) { if (r != DXGI_ERROR_WAIT_TIMEOUT) { printf("lost: %08lx\n", r); exit(1); } return 0; }
  if (about.LastPresentTime.QuadPart && keep && count < MOST) { ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); ID3D11DeviceContext_CopyResource(hand, (ID3D11Resource *)part, (ID3D11Resource *)whole);
    if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { BYTE *to = malloc(W * H * 4); for (int y = 0; y < H; y++) memcpy(to + y * W * 4, (BYTE *)map.pData + y * map.RowPitch, W * 4); ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0);
      kept[count] = to; when[count++] = about.LastPresentTime.QuadPart / freq; if (pressed && about.AccumulatedFrames > 1) missed += about.AccumulatedFrames - 1; }
    ID3D11Texture2D_Release(whole); }
  IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies); return 1;
}
static void key(WORD k, int up) { INPUT i = { 0 }; i.type = INPUT_KEYBOARD; i.ki.wVk = k; i.ki.wScan = MapVirtualKeyA(k, 0); i.ki.dwFlags = up ? KEYEVENTF_KEYUP : 0; SendInput(1, &i, sizeof i); }
static void button(DWORD what) { INPUT i = { 0 }; i.type = INPUT_MOUSE; i.mi.dwFlags = what; SendInput(1, &i, sizeof i); }
static WORD code(const char *k) { if (!strcmp(k, "ctrl")) return VK_CONTROL; if (!strcmp(k, "shift")) return VK_SHIFT; if (!strcmp(k, "alt")) return VK_MENU; if (!strcmp(k, "comma")) return VK_OEM_COMMA; if (!strcmp(k, "esc")) return VK_ESCAPE; if (!strcmp(k, "f11")) return VK_F11; if (!strcmp(k, "tab")) return VK_TAB; return (WORD)(k[0] >= 'a' ? k[0] - 32 : k[0]); }
static DWORD WINAPI act(void *w) {
  timeBeginPeriod(1); Sleep(200);
  if (!strcmp(all[3], "key")) { char t[100]; WORD codes[8]; int n = 0; strcpy(t, all[4]); for (char *p = strtok(t, "+"); p; p = strtok(0, "+")) codes[n++] = code(p); for (int i = 0; i + 1 < n; i++) key(codes[i], 0); Sleep(30); pressed = now(); key(codes[n - 1], 0); Sleep(20); for (int i = n; i--;) key(codes[i], 1); }
  else if (!strcmp(all[3], "run")) { STARTUPINFOA i = { sizeof i }; PROCESS_INFORMATION p; pressed = now(); if (!CreateProcessA(0, all[4], 0, 0, 0, 0, 0, 0, &i, &p)) printf("it does not start: %lu ", GetLastError()); }
  else if (!strcmp(all[3], "move")) { pressed = now(); SetCursorPos(atoi(all[4]), atoi(all[5])); button(MOUSEEVENTF_MOVE); }
  else { int x = atoi(all[4]), y = atoi(all[5]); SetCursorPos(x, y); button(MOUSEEVENTF_MOVE); Sleep(400); pressed = now(); button(MOUSEEVENTF_LEFTDOWN);
    if (!strcmp(all[3], "drag")) { int tx = atoi(all[6]), ty = atoi(all[7]); double far_ = hypot(tx - x, ty - y); Sleep(60); double t = now(); for (int k = 1; 6 * k <= far_; k++) { SetCursorPos(x + (int)((tx - x) * 6 * k / far_), y + (int)((ty - y) * 6 * k / far_)); button(MOUSEEVENTF_MOVE); while (now() < t + 8 * k) Sleep(1); } Sleep(300); } else Sleep(30);
    button(MOUSEEVENTF_LEFTUP); }
  return 0;
}
static void put(int k) {
  char name[400]; int w = W / 2, h = H / 2, row = (w * 3 + 3) & ~3; sprintf(name, "%s-%02d-%d.bmp", all[2], k, (int)floor(when[k] - pressed + .5)); FILE *f = fopen(name, "wb"); if (!f) return; BITMAPFILEHEADER a = { 0x4D42, 54 + row * h, 0, 0, 54 }; BITMAPINFOHEADER b = { 40, w, h, 1, 24 }; fwrite(&a, 14, 1, f); fwrite(&b, 40, 1, f); BYTE *line = calloc(row, 1);
  for (int y = h - 1; y >= 0; y--) { for (int x = 0; x < w; x++) for (int c = 0; c < 3; c++) { BYTE *p = kept[k] + (2 * y * W + 2 * x) * 4 + c; line[x * 3 + c] = (p[0] + p[4] + p[W * 4] + p[W * 4 + 4] + 2) / 4; } fwrite(line, row, 1, f); } free(line); fclose(f);
}
int main(int n, char **words) {
  all = words; many = n; LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); SetPriorityClass(GetCurrentProcess(), HIGH_PRIORITY_CLASS); double most = atof(all[1]);
  IDXGIFactory1 *f; IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f);
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue; W = d.DesktopCoordinates.right; H = d.DesktopCoordinates.bottom;
    IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  D3D11_TEXTURE2D_DESC t = { W, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; if (r = ID3D11Device_CreateTexture2D(card, &t, 0, &part)) { printf("no memory: %08lx\n", r); return 1; }
  for (int k = 0; k < 20 && look(60, 0); k++); CreateThread(0, 0, act, 0, 0, 0); while (!pressed || now() < pressed + most) { if (!pressed && count) { free(kept[0]); count = 0; } look(8, 1); }
  for (int k = 0; k < count; k++) put(k); printf("%d pictures in %d ms, at", count, (int)most); for (int k = 0; k < count; k++) printf(" %d", (int)floor(when[k] - pressed + .5)); printf("; %d missed\n", missed); return 0;
}
