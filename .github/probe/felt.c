// felt.exe WHAT TIMES X Y [FILE]: presses a key (key), a button of the mouse (click) turns the wheel (wheel) or changes the tab (tab) at X,Y so many times, at any moment between two pictures of the screen, and says how many
// milliseconds later the compositor of Windows showed what came of it, by the Desktop Duplication of DXGI.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <d3d11.h>
#include <dxgi1_2.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dxguid.lib")
#pragma comment(lib, "user32.lib")
static double freq; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; static int W, H, L, T; static DWORD *is, *was;
// The next picture, if there is a new one within so many milliseconds: when it was on the screen, or 0.
static double look(int ms) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; double at = 0; D3D11_MAPPED_SUBRESOURCE map; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, ms, &about, &it); if (r) { if (r != DXGI_ERROR_WAIT_TIMEOUT) { printf("lost: %08lx\n", r); exit(1); } return 0; }
  if (about.LastPresentTime.QuadPart) { ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); D3D11_BOX box = { L, T, 0, L + W, T + H, 1 }; ID3D11DeviceContext_CopySubresourceRegion(hand, (ID3D11Resource *)part, 0, 0, 0, 0, (ID3D11Resource *)whole, 0, &box);
    if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { for (int y = 0; y < H; y++) memcpy(is + y * W, (char *)map.pData + y * (size_t)map.RowPitch, W * 4); ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0); }
    at = about.LastPresentTime.QuadPart / freq; ID3D11Texture2D_Release(whole); }
  IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies); return at;
}
static int changed(void) { int n = 0; for (int i = 0; i < W * H; i++) n += is[i] != was[i]; return n; }
static void act(char what, int step) {
  // Ctrl+Tab: the other of two tabs.
  if (what == 't') { INPUT k[4] = { 0 }; WORD v[4] = { VK_CONTROL, VK_TAB, VK_TAB, VK_CONTROL }; for (int i = 0; i < 4; i++) { k[i].type = INPUT_KEYBOARD; k[i].ki.wVk = v[i]; k[i].ki.wScan = MapVirtualKeyA(v[i], 0); k[i].ki.dwFlags = i > 1 ? KEYEVENTF_KEYUP : 0; } SendInput(4, k, sizeof *k); return; }
  INPUT i = { 0 }; if (what == 'k') { i.type = INPUT_KEYBOARD; i.ki.wVk = step ? VK_BACK : 'M'; i.ki.wScan = MapVirtualKeyA(i.ki.wVk, 0); SendInput(1, &i, sizeof i); i.ki.dwFlags = KEYEVENTF_KEYUP; }
  else { i.type = INPUT_MOUSE; i.mi.dwFlags = what == 'c' ? step ? MOUSEEVENTF_LEFTUP : MOUSEEVENTF_LEFTDOWN : MOUSEEVENTF_WHEEL; if (what == 'w') i.mi.mouseData = step ? 120 : (DWORD)-120; }
  if (what != 'k') SendInput(1, &i, sizeof i); else { Sleep(0); SendInput(1, &i, sizeof i); }
}
static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int n, char **all) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); SetPriorityClass(GetCurrentProcess(), HIGH_PRIORITY_CLASS); char what = all[1][0]; int times = atoi(all[2]), X = atoi(all[3]), Y = atoi(all[4]), lost = 0, count = 0; double *took = calloc(times * 2, 8), *each = calloc(times * 2, 8), *when = calloc(times * 2, 8);
  IDXGIFactory1 *f; IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f);
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue;
    IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  // A strip around the place, wide enough for two letters.
  W = 160; H = 60; L = what == 'k' ? X - 60 : X + 30; T = Y - 30; is = calloc(W * H, 4); was = calloc(W * H, 4); D3D11_TEXTURE2D_DESC t = { W, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; if (r = ID3D11Device_CreateTexture2D(card, &t, 0, &part)) { printf("no memory: %08lx\n", r); return 1; }
  SetCursorPos(X, Y); if (what != 'w' && what != 't') { act('c', 0); act('c', 1); } Sleep(700); while (look(200)); srand(7);
  for (int k = 0; k < times * 2; k++) {
    // At rest again, and then at any moment.
    double until = now() + (what == 'w' || what == 't' ? 620 : 190) + rand() % 90 + (rand() % 100) / 100.0; while (now() < until) look(4); memcpy(was, is, W * H * 4);
    double from = now(), seen = 0; when[k] = from; act(what, k & 1); while (!seen && now() - from < 700) { double at = look(8); if (at && at > from && changed() > 60) seen = at; }
    if (seen) took[count++] = seen - from; else lost++; each[k] = seen ? seen - from : -1;
  }
  if (n > 5) { FILE *f = fopen(all[5], "w"); for (int k = 0; k < times * 2; k++) fprintf(f, "%.3f %.3f\n", each[k], when[k]); fclose(f); } if (!count) { printf("nothing was to be seen\n"); return 1; } qsort(took, count, 8, by);
  printf("%s: median %.1f ms, a tenth below %.1f, nine tenths below %.1f, the longest %.1f (%d times, %d not seen)\n", all[1], took[count / 2], took[count / 10], took[count * 9 / 10], took[count - 1], count, lost); return 0;
}
