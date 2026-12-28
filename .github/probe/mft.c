// Which films Windows can unpack by itself, by the decoders that Media Foundation has (they use the graphics card where there is one, and otherwise the processor), and what a film costs that way:
// mft FILE...: all pictures of a file as NV12, as fast as it goes.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <mfapi.h>
#include <mfidl.h>
#include <mfreadwrite.h>
#include <mferror.h>
#include <mftransform.h>
#include <stdio.h>
#pragma comment(lib, "mfplat.lib")
#pragma comment(lib, "mfreadwrite.lib")
#pragma comment(lib, "mfuuid.lib")
#pragma comment(lib, "ole32.lib")
static double ms(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static double per_ms(void) { ULONG64 a, b; SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_HIGHEST); QueryThreadCycleTime(GetCurrentThread(), &a); double t = ms(); while (ms() < t + 200) {} QueryThreadCycleTime(GetCurrentThread(), &b); SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_NORMAL); return (b - a) / (ms() - t); }
static void list(const char *name, GUID kind) {
  MFT_REGISTER_TYPE_INFO in = { MFMediaType_Video, kind }; IMFActivate **all = 0; UINT32 n = 0;
  HRESULT hr = MFTEnumEx(MFT_CATEGORY_VIDEO_DECODER, MFT_ENUM_FLAG_ALL, &in, 0, &all, &n); printf("%-6s %08lx %u:", name, hr, n);
  for (UINT32 i = 0; i < n; i++) {
    WCHAR *what = 0; UINT32 len, flags = 0; IMFActivate_GetAllocatedString(all[i], &MFT_FRIENDLY_NAME_Attribute, &what, &len); IMFActivate_GetUINT32(all[i], &MF_TRANSFORM_FLAGS_Attribute, &flags);
    IMFTransform *t = 0; HRESULT made = IMFActivate_ActivateObject(all[i], &IID_IMFTransform, (void **)&t); UINT32 aware = 0; IMFAttributes *a = 0;
    if (t && SUCCEEDED(IMFTransform_GetAttributes(t, &a))) IMFAttributes_GetUINT32(a, &MF_SA_D3D11_AWARE, &aware);
    printf(" [%ls, flags %x, made %08lx, takes a Direct3D 11 device: %u]", what ? what : L"?", flags, made, aware);
  }
  printf("\n");
}
static void play(const char *file, double each) {
  WCHAR w[MAX_PATH]; MultiByteToWideChar(CP_UTF8, 0, file, -1, w, MAX_PATH); IMFSourceReader *r = 0; HRESULT hr = MFCreateSourceReaderFromURL(w, 0, &r); if (FAILED(hr)) { printf("%s: no reader %08lx\n", file, hr); return; }
  IMFMediaType *t; MFCreateMediaType(&t); IMFMediaType_SetGUID(t, &MF_MT_MAJOR_TYPE, &MFMediaType_Video); IMFMediaType_SetGUID(t, &MF_MT_SUBTYPE, &MFVideoFormat_NV12);
  hr = IMFSourceReader_SetCurrentMediaType(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, t); if (FAILED(hr)) { printf("%s: nobody unpacks it %08lx\n", file, hr); return; }
  ULONG64 a, b; QueryProcessCycleTime(GetCurrentProcess(), &a); double began = ms(), first = 0; int n = 0; DWORD bytes = 0; unsigned sum = 0;
  for (;;) {
    DWORD flags; LONGLONG at; IMFSample *s = 0; hr = IMFSourceReader_ReadSample(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, 0, &flags, &at, &s); if (FAILED(hr) || flags & MF_SOURCE_READERF_ENDOFSTREAM) break; if (!s) continue;
    IMFMediaBuffer *m; IMFSample_ConvertToContiguousBuffer(s, &m); BYTE *p; IMFMediaBuffer_Lock(m, &p, 0, &bytes); for (DWORD i = 0; i < bytes; i += 4096) sum += p[i]; IMFMediaBuffer_Unlock(m); IMFMediaBuffer_Release(m); IMFSample_Release(s); if (!n++) first = ms() - began;
  }
  QueryProcessCycleTime(GetCurrentProcess(), &b); printf("%s: %d pictures of %lu bytes in %.0f ms, the first after %.0f; %.2f ms of the processor each (end %08lx, sum %u)\n", file, n, bytes, ms() - began, first, (b - a) / each / (n ? n : 1), hr, sum);
}
int main(int c, char **v) {
  setvbuf(stdout, 0, _IONBF, 0); CoInitializeEx(0, COINIT_MULTITHREADED); printf("Media Foundation: %08lx\n", MFStartup(MF_VERSION, MFSTARTUP_FULL)); double each = per_ms();
  list("H.264", MFVideoFormat_H264); list("HEVC", MFVideoFormat_HEVC); list("VP8", MFVideoFormat_VP80); list("VP9", MFVideoFormat_VP90); list("AV1", MFVideoFormat_AV1); list("MPEG-4", MFVideoFormat_MP4V);
  for (int i = 1; i < c; i++) play(v[i], each);
}
