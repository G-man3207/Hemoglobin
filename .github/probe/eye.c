// eye.exe X Y HEIGHT MILLISECONDS FILE: takes each picture that the compositor of Windows makes, by the Desktop Duplication of DXGI, and of it three columns at X + 8, 32 and 56 from Y down:
// for each new one the milliseconds since the begin (a double) and 3 pixels a row. Says "ready" once it looks. A photograph with GDI holds the compositor up, this doesn't.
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
int main(int n, char **all) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1000.0; SetProcessDPIAware(); int X = atoi(all[1]), Y = atoi(all[2]), H = atoi(all[3]), ms = atoi(all[4]), left = 0; FILE *out = fopen(all[5], "wb");
  IDXGIOutputDuplication *copies = 0; ID3D11Device *card = 0; ID3D11DeviceContext *hand = 0; ID3D11Texture2D *part; IDXGIFactory1 *f; HRESULT r = CreateDXGIFactory1(&IID_IDXGIFactory1, (void **)&f); IDXGIAdapter1 *a; IDXGIOutput *o;
  for (UINT i = 0; !copies && IDXGIFactory1_EnumAdapters1(f, i, &a) == S_OK; i++) for (UINT j = 0; !copies && IDXGIAdapter1_EnumOutputs(a, j, &o) == S_OK; j++) { DXGI_OUTPUT_DESC d; IDXGIOutput_GetDesc(o, &d); if (!d.AttachedToDesktop || X < d.DesktopCoordinates.left || X >= d.DesktopCoordinates.right || d.DesktopCoordinates.top) continue; left = d.DesktopCoordinates.left; IDXGIOutput1 *one; IDXGIOutput_QueryInterface(o, &IID_IDXGIOutput1, (void **)&one);
    r = D3D11CreateDevice((IDXGIAdapter *)a, D3D_DRIVER_TYPE_UNKNOWN, 0, 0, 0, 0, D3D11_SDK_VERSION, &card, 0, &hand); if (!r) r = IDXGIOutput1_DuplicateOutput(one, (IUnknown *)card, &copies); }
  if (!copies) { printf("no eye: %08lx\n", r); return 1; }
  D3D11_TEXTURE2D_DESC t = { 49, H, 1, 1, DXGI_FORMAT_B8G8R8A8_UNORM, { 1, 0 }, D3D11_USAGE_STAGING, 0, D3D11_CPU_ACCESS_READ, 0 }; if (r = ID3D11Device_CreateTexture2D(card, &t, 0, &part)) { printf("no memory: %08lx\n", r); return 1; }
  DWORD *row = malloc(H * 12), *was = calloc(H, 12); double begin = now(); int looks = 0; printf("ready\n"); fflush(stdout);
  while (now() - begin < ms) {
    DXGI_OUTDUPL_FRAME_INFO about; IDXGIResource *it; r = IDXGIOutputDuplication_AcquireNextFrame(copies, 30, &about, &it); if (r == DXGI_ERROR_WAIT_TIMEOUT) continue; if (r) { printf("lost: %08lx\n", r); break; }
    if (about.LastPresentTime.QuadPart) {
      ID3D11Texture2D *whole; IDXGIResource_QueryInterface(it, &IID_ID3D11Texture2D, (void **)&whole); D3D11_BOX box = { X - left + 8, Y, 0, X - left + 57, Y + H, 1 }; ID3D11DeviceContext_CopySubresourceRegion(hand, (ID3D11Resource *)part, 0, 0, 0, 0, (ID3D11Resource *)whole, 0, &box); D3D11_MAPPED_SUBRESOURCE map; looks++;
      if (!ID3D11DeviceContext_Map(hand, (ID3D11Resource *)part, 0, D3D11_MAP_READ, 0, &map)) { for (int y = 0; y < H; y++) { DWORD *p = (DWORD *)((char *)map.pData + y * (size_t)map.RowPitch); for (int k = 0; k < 3; k++) row[y * 3 + k] = p[k * 24]; } ID3D11DeviceContext_Unmap(hand, (ID3D11Resource *)part, 0);
        if (memcmp(row, was, H * 12)) { double at = about.LastPresentTime.QuadPart / freq - begin; fwrite(&at, 8, 1, out); fwrite(row, 12, H, out); memcpy(was, row, H * 12); } }
      ID3D11Texture2D_Release(whole);
    }
    IDXGIResource_Release(it); IDXGIOutputDuplication_ReleaseFrame(copies);
  }
  fclose(out); printf("%d\n", looks); return 0;
}
