// begun.exe ROUNDS GREEN URL NAME PROGRAM MORE [NAME PROGRAM MORE]...: starts each program in turns with MORE (or -) and URL, whose page is all of the colour GREEN (hex, rrggbb), and says how many ms after that the compositor shows
// the first picture with a new window in it, and the first with the page. Each has a profile of its own in LOCALAPPDATA\NAME, used from the second round on; the first round counts for nothing.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <tlhelp32.h>
#include <d3d11.h>
#include <dxgi1_2.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#pragma comment(lib, "d3d11.lib")
#pragma comment(lib, "dxgi.lib")
#pragma comment(lib, "dxguid.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "winmm.lib")
static double freq; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; }
static IDXGIOutputDuplication *copies; static ID3D11Device *card; static ID3D11DeviceContext *hand; static ID3D11Texture2D *part; static int W, H; static DWORD was[20000], is[20000]; static DWORD green;
// The points of a net over the screen: how many are other than before, and how many are green. 0 pictures: -1.
static int look(int ms, int *others, int *greens, double *when) {
  DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; D3D11_MAPPED_SUBRESOURCE map; HRESULT r = IDXGIOutputDuplication_AcquireNextFrame(copies, ms, &about, &it); if (r) { if (r != DXGI_ERROR_WAIT_TIMEOUT) { printf("lost: %08lx\n", r); exit(1); } return 0; } int ok = 0;
  if (about.LastPresentTime.QuadPart) { ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); ID3D11DeviceContext_CopyResource(hand, (ID3D11Resource *)part, (ID3D11Resource *)whole);
    if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { int n = 0; *others = *greens = 0; for (int y = 8; y < H - 60; y += 16) for (int x = 8; x < W; x += 16) { DWORD c = ((DWORD *)((BYTE *)map.pData + y * map.RowPitch))[x] & 0xFFFFFF; is[n] = c; if (c != was[n]) ++*others; if (c == green) ++*greens; n++; }
      ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0); *when = about.LastPresentTime.QuadPart / freq; ok = 1; } ID3D11Texture2D_Release(whole); }
  IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies); return ok;
}
static void end(const char *program) {
  const char *name = strrchr(program, '\\'); name = name ? name + 1 : program; for (int k = 0; k < 40; k++) { int n = 0; HANDLE s = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0); PROCESSENTRY32 e = { sizeof e }; for (BOOL b = Process32First(s, &e); b; b = Process32Next(s, &e)) if (!_stricmp(e.szExeFile, name)) { n++; HANDLE p = OpenProcess(PROCESS_TERMINATE, 0, e.th32ProcessID); if (p) { TerminateProcess(p, 0); CloseHandle(p); } } CloseHandle(s); if (!n) return; Sleep(100); }
}
static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
int main(int n, char **all) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); timeBeginPeriod(1); int rounds = atoi(all[1]); green = strtoul(all[2], 0, 16); char *url = all[3]; int many = (n - 4) / 3; static double first[6][200], page[6][200]; static int count[6];
  IDXGIFactory1 *f; IDXGIAdapter1 *a; IDXGIOutput *o; IDXGIOutput1 *one; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f);
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || d.DesktopCoordinates.left || d.DesktopCoordinates.top) continue; W = d.DesktopCoordinates.right; H = d.DesktopCoordinates.bottom;
    IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one); r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  D3D11_TEXTURE2D_DESC t = { W, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; if (r = ID3D11Device_CreateTexture2D(card, &t, 0, &part)) { printf("no memory: %08lx\n", r); return 1; }
  char base[400]; GetEnvironmentVariableA("LOCALAPPDATA", base, 400);
  for (int k = 0; k <= rounds; k++) for (int m = 0; m < many; m++) { int x = k % 2 ? many - 1 - m : m, others, greens; double when; char line[2000], dir[600]; char *name = all[4 + 3 * x], *program = all[5 + 3 * x], *more = all[6 + 3 * x];
    snprintf(dir, 600, "%s\\begun-%s", base, name); CreateDirectoryA(dir, 0); snprintf(line, 2000, "\"%s\" %s%s%s %s", program, strcmp(more, "-") ? more : "", strstr(more, "data-dir=") ? dir : "", "", url); if (!strstr(more, "data-dir=")) SetEnvironmentVariableA("LOCALAPPDATA", dir);
    for (int j = 0; j < 60 && look(40, &others, &greens, &when); j++); memcpy(was, is, sizeof is); STARTUPINFOA s = { sizeof s }; PROCESS_INFORMATION p; double t0 = now(), w0 = 0, p0 = 0;
    if (!CreateProcessA(0, line, 0, 0, 0, 0, 0, 0, &s, &p)) { printf("%s doesn't start: %lu\n", name, GetLastError()); SetEnvironmentVariableA("LOCALAPPDATA", base); continue; } SetEnvironmentVariableA("LOCALAPPDATA", base); CloseHandle(p.hThread); CloseHandle(p.hProcess);
    while (!p0 && now() < t0 + 12000) if (look(20, &others, &greens, &when)) { if (!w0 && others > 250) w0 = when; if (greens > 250) p0 = when; }
    if (k && p0) { first[x][count[x]] = w0 - t0; page[x][count[x]++] = p0 - t0; } else if (k) printf("%s: round %d without the page\n", name, k); Sleep(700); end(program); Sleep(500); }
  for (int x = 0; x < many; x++) { int c = count[x]; if (!c) { printf("%s: nothing\n", all[4 + 3 * x]); continue; } qsort(first[x], c, 8, by); qsort(page[x], c, 8, by); printf("%-7s %d starts: the window after %.0f ms (a quarter by %.0f, nine tenths by %.0f), the page after %.0f (%.0f, %.0f)\n", all[4 + 3 * x], c, first[x][c / 2], first[x][c / 4], first[x][c * 9 / 10], page[x][c / 2], page[x][c / 4], page[x][c * 9 / 10]); }
  return 0;
}
