// compose.exe WAY TIMES: a window of its own shows something new after a rest, right after a key, and says how many milliseconds later the compositor of Windows had it on the screen, by the Desktop Duplication of DXGI.
// WAY, with + between: gdi (BitBlt, as ours draws), and then at once one of flush (another thread calls DwmFlush, as ours does since 0.7.1), commit (an empty visual of DirectComposition moves), pixel (one with a pixel that
// shines through), chain (that pixel comes from a chain of pictures), border (another colour for the frame), move (the window itself goes one pixel to the side), wait (commit, and WaitForCommitCompletion in another thread).
// In place of gdi: flip (all of the window from a chain of pictures, as games do), surface (from a surface of DirectComposition). quiet: without the key.
// compose.exe costs WIDE HIGH: what it takes to have such a chain for a window of that size: memory of this process and time, step by step, and to bring a letter and all of the picture to the screen, beside BitBlt.
#define UNICODE
#include <windows.h>
#include <d3d11.h>
#include <dxgi1_3.h>
#include <dcomp.h>
#include <dwmapi.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dcomp.lib")
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#include <psapi.h>
#pragma comment(lib, "psapi.lib")
static double freq; static double now() { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static void check(HRESULT r, const char *what) { if (FAILED(r)) { printf("%s: %08lx\n", what, r); exit(1); } }
enum { W = 160, H = 60, X = 200, Y = 150, WIDE = 400, HIGH = 200 };
static IDXGIOutputDuplication *copies; static ID3D11Device *eye; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; static DWORD is[W * H], was[W * H];
static HWND w; static HDC mem; static DWORD *bits;
static void pump() { MSG m; while (PeekMessageW(&m, 0, 0, 0, PM_REMOVE)) DispatchMessageW(&m); }
// The next picture of the screen, if there is one within so many milliseconds: when it was there, or 0.
static double look(int ms) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; double at = 0; D3D11_MAPPED_SUBRESOURCE map; pump(); HRESULT r = copies->AcquireNextFrame(ms, &about, &it); if (r == DXGI_ERROR_WAIT_TIMEOUT) return 0; check(r, "lost");
  if (about.LastPresentTime.QuadPart) { ID3D11Texture2D *whole; it->QueryInterface(__uuidof(ID3D11Texture2D), (void **)&whole); D3D11_BOX box = { X, Y, 0, X + W, Y + H, 1 }; hand->CopySubresourceRegion(part, 0, 0, 0, 0, whole, 0, &box);
    if (SUCCEEDED(hand->Map(part, 0, D3D11_MAP_READ, 0, &map))) { for (int y = 0; y < H; y++) memcpy(is + y * W, (char *)map.pData + y * (size_t)map.RowPitch, W * 4); hand->Unmap(part, 0); }
    at = about.LastPresentTime.QuadPart / freq; whole->Release(); }
  it->Release(); copies->ReleaseFrame(); return at;
}
static int changed() { int n = 0; for (int i = 0; i < W * H; i++) n += is[i] != was[i]; return n; }
static void put(HDC d) { BitBlt(d, 0, 0, WIDE, HIGH, mem, 0, 0, SRCCOPY); }
static LRESULT CALLBACK proc(HWND h, UINT m, WPARAM a, LPARAM b) { if (m == WM_ERASEBKGND) return 1; if (m == WM_PAINT) { PAINTSTRUCT p; put(BeginPaint(h, &p)); EndPaint(h, &p); return 0; } return DefWindowProcW(h, m, a, b); }
static HANDLE go; static IDCompositionDevice *table; static bool waits;
static DWORD WINAPI other(void *) { for (;;) { WaitForSingleObject(go, INFINITE); if (waits) table->WaitForCommitCompletion(); else DwmFlush(); } }
static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
static double memory() { PROCESS_MEMORY_COUNTERS_EX m = { sizeof m }; GetProcessMemoryInfo(GetCurrentProcess(), (PROCESS_MEMORY_COUNTERS *)&m, sizeof m); return m.PrivateUsage / 1048576.0; }
static double spent() { FILETIME a, b, k, u; GetProcessTimes(GetCurrentProcess(), &a, &b, &k, &u); return ((((ULONGLONG)k.dwHighDateTime << 32) | k.dwLowDateTime) + (((ULONGLONG)u.dwHighDateTime << 32) | u.dwLowDateTime)) / 1e4; }
static int costs(int wide, int high) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); double t = now(), m = memory(); auto say = [&](const char *what) { double u = now(), n = memory(); printf("  %-44s %7.1f ms, %+6.1f MB\n", what, u - t, n - m); t = now(); m = memory(); };
  WNDCLASSW c = { 0 }; c.lpfnWndProc = DefWindowProcW; c.hInstance = GetModuleHandleW(0); c.lpszClassName = L"Costs"; RegisterClassW(&c); w = CreateWindowExW(WS_EX_TOPMOST, c.lpszClassName, L"costs", WS_POPUP | WS_VISIBLE, 0, 0, wide, high, 0, 0, c.hInstance, 0); pump(); say("a window");
  BITMAPINFO about = { { sizeof(BITMAPINFOHEADER), wide, -high, 1, 32, BI_RGB } }; mem = CreateCompatibleDC(0); SelectObject(mem, CreateDIBSection(mem, &about, DIB_RGB_COLORS, (void **)&bits, 0, 0)); for (int i = 0; i < wide * high; i++) bits[i] = i * 0x9E3779B1; HDC d = GetDC(w); BitBlt(d, 0, 0, wide, high, mem, 0, 0, SRCCOPY); GdiFlush(); say("its picture, and drawn by GDI");
  double a = spent(); for (int k = 0; k < 200; k++) { BitBlt(d, 0, 0, wide, high, mem, 0, 0, SRCCOPY); GdiFlush(); Sleep(2); } printf("  BitBlt: all of it %.2f ms of the processor", (spent() - a) / 200); a = spent(); for (int k = 0; k < 2000; k++) { BitBlt(d, 100, 100, 20, 30, mem, 100, 100, SRCCOPY); GdiFlush(); } printf(", a letter %.3f\n", (spent() - a) / 2000); t = now(); m = memory();
  ID3D11Device *card = 0; ID3D11DeviceContext *own; IDXGIDevice *dev; IDXGIFactory2 *f; D3D_FEATURE_LEVEL level; HRESULT r = D3D11CreateDevice(0, D3D_DRIVER_TYPE_HARDWARE, 0, D3D11_CREATE_DEVICE_BGRA_SUPPORT, 0, 0, D3D11_SDK_VERSION, &card, &level, &own); if (FAILED(r)) check(D3D11CreateDevice(0, D3D_DRIVER_TYPE_WARP, 0, D3D11_CREATE_DEVICE_BGRA_SUPPORT, 0, 0, D3D11_SDK_VERSION, &card, &level, &own), "card"); card->QueryInterface(__uuidof(IDXGIDevice), (void **)&dev); say(FAILED(r) ? "the card (Windows in place of one)" : "the card");
  IDXGIAdapter *ad; DXGI_ADAPTER_DESC ab; dev->GetAdapter(&ad); ad->GetDesc(&ab); printf("  it is %ls\n", ab.Description); ad->GetParent(__uuidof(IDXGIFactory2), (void **)&f); check(DCompositionCreateDevice(dev, __uuidof(IDCompositionDevice), (void **)&table), "table"); IDCompositionTarget *target; IDCompositionVisual *root; IDXGISwapChain1 *chain; table->CreateTargetForHwnd(w, TRUE, &target); table->CreateVisual(&root);
  DXGI_SWAP_CHAIN_DESC1 s = { 0 }; s.Width = wide; s.Height = high; s.Format = DXGI_FORMAT_B8G8R8A8_UNORM; s.SampleDesc.Count = 1; s.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT; s.BufferCount = 2; s.SwapEffect = DXGI_SWAP_EFFECT_FLIP_SEQUENTIAL; s.AlphaMode = DXGI_ALPHA_MODE_IGNORE; check(f->CreateSwapChainForComposition(card, &s, 0, &chain), "chain"); root->SetContent(chain); target->SetRoot(root); table->Commit(); say("a chain of two pictures of that size");
  auto put = [&](int x, int y, int cx, int cy) { ID3D11Texture2D *into; chain->GetBuffer(0, __uuidof(ID3D11Texture2D), (void **)&into); D3D11_BOX box = { (UINT)x, (UINT)y, 0, (UINT)x + cx, (UINT)y + cy, 1 }; own->UpdateSubresource(into, 0, &box, bits + y * wide + x, wide * 4, 0); into->Release(); RECT dirty = { x, y, x + cx, y + cy }; DXGI_PRESENT_PARAMETERS p = { 1, &dirty, 0, 0 }; bool all = cx == wide && cy == high; if (all) chain->Present(0, 0); else chain->Present1(0, 0, &p); };
  put(0, 0, wide, high); put(0, 0, wide, high); say("the first two pictures"); a = spent(); for (int k = 0; k < 200; k++) { put(0, 0, wide, high); Sleep(2); } printf("  the chain: all of it %.2f ms of the processor", (spent() - a) / 200); a = spent(); for (int k = 0; k < 500; k++) { put(100, 100, 20, 30); Sleep(1); } printf(", a letter %.3f\n", (spent() - a) / 500); say("after 700 more pictures"); return 0;
}
int main(int, char **all) {
  if (!strcmp(all[1], "costs")) return costs(atoi(all[2]), atoi(all[3]));
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); SetPriorityClass(GetCurrentProcess(), HIGH_PRIORITY_CLASS); const char *way = all[1]; int times = atoi(all[2]); auto has = [&](const char *x) { return strstr(way, x) != 0; };
  IDXGIFactory2 *f; check(CreateDXGIFactory1(__uuidof(IDXGIFactory2), (void **)&f), "factory"); IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = E_FAIL;
  for (UINT i = 0; !copies && f->EnumAdapters1(i, &a) == S_OK; i++) for (UINT j = 0; !copies && a->EnumOutputs(j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; o->GetDesc(&d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue;
    o->QueryInterface(__uuidof(IDXGIOutput1), (void **)&one); r = D3D11CreateDevice(a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &eye, 0, &hand); if (SUCCEEDED(r)) r = one->DuplicateOutput(eye, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  D3D11_TEXTURE2D_DESC t = { W, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; check(eye->CreateTexture2D(&t, 0, &part), "strip");
  WNDCLASSW c = { 0 }; c.lpfnWndProc = proc; c.hInstance = GetModuleHandleW(0); c.lpszClassName = L"Compose"; c.hCursor = LoadCursorW(0, IDC_ARROW); RegisterClassW(&c);
  BITMAPINFO about = { { sizeof(BITMAPINFOHEADER), WIDE, -HIGH, 1, 32, BI_RGB } }; mem = CreateCompatibleDC(0); SelectObject(mem, CreateDIBSection(mem, &about, DIB_RGB_COLORS, (void **)&bits, 0, 0)); for (int i = 0; i < WIDE * HIGH; i++) bits[i] = 0xFFDDDDDD;
  bool whole = has("flip") || has("surface"); w = CreateWindowExW(WS_EX_TOPMOST | (whole ? WS_EX_NOREDIRECTIONBITMAP : 0), c.lpszClassName, L"compose", WS_POPUP | WS_VISIBLE, X - 40, Y - 40, WIDE, HIGH, 0, 0, c.hInstance, 0); SetForegroundWindow(w); SetCursorPos(X + 700, Y + 300);
  // Our own card for what goes to the compositor, as the browser has one: a graphics card, or Windows in place of one.
  ID3D11Device *card = 0; ID3D11DeviceContext *own = 0; IDXGIDevice *dev = 0; D3D_FEATURE_LEVEL level; bool needs = has("pixel") || has("chain") || whole;
  if (needs) { r = D3D11CreateDevice(0, D3D_DRIVER_TYPE_HARDWARE, 0, D3D11_CREATE_DEVICE_BGRA_SUPPORT, 0, 0, D3D11_SDK_VERSION, &card, &level, &own); if (FAILED(r)) check(D3D11CreateDevice(0, D3D_DRIVER_TYPE_WARP, 0, D3D11_CREATE_DEVICE_BGRA_SUPPORT, 0, 0, D3D11_SDK_VERSION, &card, &level, &own), "card"); card->QueryInterface(__uuidof(IDXGIDevice), (void **)&dev); }
  IDCompositionTarget *target = 0; IDCompositionVisual *root = 0; IDCompositionSurface *face = 0; IDXGISwapChain1 *chain = 0;
  auto draw = [&](DWORD colour, int wide, int high) { POINT at; ID3D11Texture2D *into; check(face->BeginDraw(0, __uuidof(ID3D11Texture2D), (void **)&into, &at), "begin"); DWORD *all = (DWORD *)malloc(wide * high * 4); for (int i = 0; i < wide * high; i++) all[i] = colour; D3D11_BOX box = { (UINT)at.x, (UINT)at.y, 0, (UINT)at.x + wide, (UINT)at.y + high, 1 }; own->UpdateSubresource(into, 0, &box, all, wide * 4, 0); free(all); into->Release(); check(face->EndDraw(), "end"); };
  auto fill = [&](float g) { ID3D11Texture2D *into; ID3D11RenderTargetView *view; chain->GetBuffer(0, __uuidof(ID3D11Texture2D), (void **)&into); card->CreateRenderTargetView(into, 0, &view); float colour[4] = { g, g, g, g ? 1.0f : 0 }; own->ClearRenderTargetView(view, colour); view->Release(); into->Release(); chain->Present(0, 0); };
  if (needs || has("commit") || has("wait")) { check(DCompositionCreateDevice(dev, __uuidof(IDCompositionDevice), (void **)&table), "table"); check(table->CreateTargetForHwnd(w, TRUE, &target), "target"); check(table->CreateVisual(&root), "visual");
    if (has("chain") || has("flip")) { DXGI_SWAP_CHAIN_DESC1 d = { 0 }; d.Width = whole ? WIDE : 1; d.Height = whole ? HIGH : 1; d.Format = DXGI_FORMAT_B8G8R8A8_UNORM; d.SampleDesc.Count = 1; d.BufferUsage = DXGI_USAGE_RENDER_TARGET_OUTPUT; d.BufferCount = 2; d.SwapEffect = DXGI_SWAP_EFFECT_FLIP_SEQUENTIAL; d.AlphaMode = DXGI_ALPHA_MODE_PREMULTIPLIED; check(f->CreateSwapChainForComposition(card, &d, 0, &chain), "chain"); fill(whole ? 0.8f : 0); root->SetContent(chain); }
    if (has("pixel") || has("surface")) { check(table->CreateSurface(whole ? WIDE : 1, whole ? HIGH : 1, DXGI_FORMAT_B8G8R8A8_UNORM, DXGI_ALPHA_MODE_PREMULTIPLIED, &face), "surface"); draw(whole ? 0xFFDDDDDD : 0, whole ? WIDE : 1, whole ? HIGH : 1); root->SetContent(face); }
    target->SetRoot(root); table->Commit(); }
  waits = has("wait"); go = CreateEventW(0, 0, 0, 0); CreateThread(0, 0, other, 0, 0, 0); if (!whole) { HDC d = GetDC(w); put(d); ReleaseDC(w, d); } double until = now() + 900; while (now() < until) look(10); srand(7);
  double *took = (double *)calloc(times, 8); int count = 0, lost = 0; double drew = 0;
  for (int k = 0; k < times; k++) {
    until = now() + 190 + rand() % 90 + (rand() % 100) / 100.0; while (now() < until) look(4); memcpy(was, is, sizeof was);
    if (!has("quiet")) { INPUT i = { 0 }; i.type = INPUT_KEYBOARD; i.ki.wVk = VK_F24; SendInput(1, &i, sizeof i); i.ki.dwFlags = KEYEVENTF_KEYUP; SendInput(1, &i, sizeof i); double t = now() + 1.2; while (now() < t) pump(); }
    double from = now(), seen = 0; DWORD colour = k & 1 ? 0xFFDDDDDD : 0xFF203080;
    if (has("flip")) fill(k & 1 ? 0.8f : 0.3f); else if (has("surface")) { draw(colour, WIDE, HIGH); table->Commit(); }
    else { for (int i = 0; i < WIDE * HIGH; i++) bits[i] = colour; HDC d = GetDC(w); put(d); GdiFlush(); ReleaseDC(w, d); }
    if (has("flush")) SetEvent(go);
    if (has("commit") || has("wait") || has("pixel")) { root->SetOffsetX((float)(k & 1)); table->Commit(); if (waits) SetEvent(go); }
    if (has("chain")) fill(0);
    if (has("border")) { COLORREF b = k & 1 ? 0x101010 : 0x141414; DwmSetWindowAttribute(w, 34, &b, 4); }
    if (has("move")) SetWindowPos(w, 0, X - 40 + (k & 1), Y - 40, 0, 0, SWP_NOSIZE | SWP_NOZORDER | SWP_NOACTIVATE);
    drew += now() - from; while (!seen && now() - from < 700) { double at = look(8); if (at && at > from && changed() > 60) seen = at; }
    if (seen) took[count++] = seen - from; else lost++;
  }
  if (!count) { printf("%-14s nothing was to be seen\n", way); return 1; } qsort(took, count, 8, by);
  printf("%-14s median %5.1f ms, a tenth below %5.1f, nine tenths below %5.1f, the longest %5.1f (%d times, %d not seen; %.2f ms for drawing)\n", way, took[count / 2], took[count / 10], took[count * 9 / 10], took[count - 1], count, lost, drew / times); fflush(stdout); ExitProcess(0);
}
