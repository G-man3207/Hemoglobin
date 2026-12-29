// How Microsoft's decoder for H.264 (Media Foundation) has to be spoken to by somebody who sends one packet after the other and pauses now and then: drain FILE.mp4
// Each way of doing it beside the plain one, picture by picture: asked for all that it has (drain) at packet 100 and 200 and then simply going on, the same with the head of the film before the next packet, a flush, its mode for calls
// (low latency), and packets as MP4 files have them (lengths in place of start codes).
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <mfapi.h>
#include <mfidl.h>
#include <mfreadwrite.h>
#include <mferror.h>
#include <mftransform.h>
#include <codecapi.h>
#include <stdio.h>
#pragma comment(lib, "mfplat.lib")
#pragma comment(lib, "mfreadwrite.lib")
#pragma comment(lib, "mfuuid.lib")
#pragma comment(lib, "ole32.lib")
#pragma comment(lib, "strmiids.lib")
DEFINE_GUID(CLSID_H264, 0x62CE7E72, 0x4C71, 0x4D20, 0xB1, 0x5D, 0x45, 0x28, 0x31, 0xA8, 0x7D, 0x9D);
typedef struct { LONGLONG time; BYTE *at; DWORD bytes; int key; } Packet; typedef struct { LONGLONG time; unsigned sum; } Seen;
static Packet packets[2000]; static int count; static BYTE *head; static UINT32 heads; static UINT32 wide, high;
static Seen plain[2000]; static int plains;
static double ms(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static void read_all(const WCHAR *file) {
  IMFSourceReader *r = 0; if (FAILED(MFCreateSourceReaderFromURL(file, 0, &r))) { printf("no reader\n"); return; } IMFMediaType *t; IMFSourceReader_GetNativeMediaType(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, &t); IMFSourceReader_SetCurrentMediaType(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, t);
  UINT64 both = 0; IMFMediaType_GetUINT64(t, &MF_MT_FRAME_SIZE, &both); wide = (UINT32)(both >> 32); high = (UINT32)both; IMFMediaType_GetAllocatedBlob(t, &MF_MT_MPEG_SEQUENCE_HEADER, &head, &heads);
  while (count < 2000) { DWORD flags; LONGLONG at; IMFSample *s = 0; if (FAILED(IMFSourceReader_ReadSample(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, 0, &flags, &at, &s)) || flags & MF_SOURCE_READERF_ENDOFSTREAM) break; if (!s) continue;
    IMFMediaBuffer *m; IMFSample_ConvertToContiguousBuffer(s, &m); BYTE *p; DWORD n; IMFMediaBuffer_Lock(m, &p, 0, &n); UINT32 key = 0; IMFSample_GetUINT32(s, &MFSampleExtension_CleanPoint, &key); packets[count].time = at; packets[count].bytes = n; packets[count].at = malloc(n); memcpy(packets[count].at, p, n); packets[count++].key = key; IMFMediaBuffer_Unlock(m); IMFMediaBuffer_Release(m); IMFSample_Release(s); }
}
static IMFTransform *made(int low, int avc1) {
  IMFTransform *x = 0; HMODULE lib = LoadLibraryExW(L"msmpeg2vdec.dll", 0, LOAD_LIBRARY_SEARCH_SYSTEM32); HRESULT(WINAPI * make)(REFCLSID, REFIID, void **) = (void *)GetProcAddress(lib, "DllGetClassObject"); IClassFactory *f = 0; make(&CLSID_H264, &IID_IClassFactory, (void **)&f); IClassFactory_CreateInstance(f, 0, &IID_IMFTransform, (void **)&x);
  IMFAttributes *a = 0; HRESULT hr = 0; if (SUCCEEDED(IMFTransform_GetAttributes(x, &a))) hr = IMFAttributes_SetUINT32(a, &CODECAPI_AVLowLatencyMode, low); if (low) printf("    low latency: %08lx\n", hr);
  IMFMediaType *in, *out; MFCreateMediaType(&in); IMFMediaType_SetGUID(in, &MF_MT_MAJOR_TYPE, &MFMediaType_Video); GUID kind = MFVideoFormat_H264; if (avc1) kind.Data1 = MAKEFOURCC('a', 'v', 'c', '1'); IMFMediaType_SetGUID(in, &MF_MT_SUBTYPE, &kind); IMFMediaType_SetUINT64(in, &MF_MT_FRAME_SIZE, (UINT64)wide << 32 | high);
  hr = IMFTransform_SetInputType(x, 0, in, 0); if (FAILED(hr)) { printf("    input type: %08lx\n", hr); return 0; }
  for (DWORD i = 0; SUCCEEDED(IMFTransform_GetOutputAvailableType(x, 0, i, &out)); i++) { GUID g; IMFMediaType_GetGUID(out, &MF_MT_SUBTYPE, &g); if (IsEqualGUID(&g, &MFVideoFormat_NV12)) { hr = IMFTransform_SetOutputType(x, 0, out, 0); break; } } if (FAILED(hr)) printf("    output type: %08lx\n", hr);
  hr = IMFTransform_ProcessMessage(x, MFT_MESSAGE_NOTIFY_BEGIN_STREAMING, 0); hr = IMFTransform_ProcessMessage(x, MFT_MESSAGE_NOTIFY_START_OF_STREAM, 0); return x;
}
static int take(IMFTransform *x, Seen *all, int n) {
  for (;;) { MFT_OUTPUT_STREAM_INFO info; IMFTransform_GetOutputStreamInfo(x, 0, &info); MFT_OUTPUT_DATA_BUFFER o = { 0 }; IMFSample *s = 0; if (!(info.dwFlags & MFT_OUTPUT_STREAM_PROVIDES_SAMPLES)) { IMFMediaBuffer *m; MFCreateAlignedMemoryBuffer(info.cbSize, 63, &m); MFCreateSample(&s); IMFSample_AddBuffer(s, m); IMFMediaBuffer_Release(m); o.pSample = s; }
    DWORD status; IMFMediaType *out; HRESULT hr = IMFTransform_ProcessOutput(x, 0, 1, &o, &status);
    if (hr == MF_E_TRANSFORM_STREAM_CHANGE) { if (s) IMFSample_Release(s); for (DWORD i = 0; SUCCEEDED(IMFTransform_GetOutputAvailableType(x, 0, i, &out)); i++) { GUID g; IMFMediaType_GetGUID(out, &MF_MT_SUBTYPE, &g); if (IsEqualGUID(&g, &MFVideoFormat_NV12)) { IMFTransform_SetOutputType(x, 0, out, 0); UINT64 size = 0; IMFMediaType_GetUINT64(out, &MF_MT_FRAME_SIZE, &size); MFVideoArea area = { 0 }; UINT32 got = 0; HRESULT has = IMFMediaType_GetBlob(out, &MF_MT_MINIMUM_DISPLAY_APERTURE, (UINT8 *)&area, sizeof area, &got); UINT32 stride = 0; IMFMediaType_GetUINT32(out, &MF_MT_DEFAULT_STRIDE, &stride);
          if (!plains) printf("    the size changes: %ux%u, to be seen of that %08lx %d,%d %ldx%ld, stride %d\n", (UINT32)(size >> 32), (UINT32)size, has, area.OffsetX.value, area.OffsetY.value, area.Area.cx, area.Area.cy, (int)stride); break; } } continue; }
    if (FAILED(hr)) { if (s) IMFSample_Release(s); if (hr != MF_E_TRANSFORM_NEED_MORE_INPUT) printf("    output %08lx after %d\n", hr, n); return n; }
    IMFMediaBuffer *m; IMFSample_ConvertToContiguousBuffer(o.pSample, &m); BYTE *p; DWORD bytes; IMFMediaBuffer_Lock(m, &p, 0, &bytes); unsigned sum = 0; for (DWORD i = 0; i < bytes; i += 61) sum = sum * 31 + p[i]; IMFMediaBuffer_Unlock(m); IMFMediaBuffer_Release(m); IMFSample_GetSampleTime(o.pSample, &all[n].time); all[n++].sum = sum; IMFSample_Release(o.pSample); if (n >= 2000) return n; } }
static HRESULT give(IMFTransform *x, Packet *p, int with_head, int avc1) {
  DWORD extra = with_head ? heads : 0; IMFMediaBuffer *m; BYTE *to; MFCreateMemoryBuffer(p->bytes + extra, &m); IMFMediaBuffer_Lock(m, &to, 0, 0); if (extra) memcpy(to, head, extra); memcpy(to + extra, p->at, p->bytes); IMFMediaBuffer_Unlock(m); IMFMediaBuffer_SetCurrentLength(m, p->bytes + extra);
  IMFSample *s; MFCreateSample(&s); IMFSample_AddBuffer(s, m); IMFSample_SetSampleTime(s, p->time); HRESULT hr = IMFTransform_ProcessInput(x, 0, s, 0); IMFSample_Release(s); IMFMediaBuffer_Release(m); return hr; }
static void way(const char *name, int low, int drains, int head_again, int flushes, int from) {
  static Seen all[2000]; IMFTransform *x = made(low, 0); if (!x) return; int n = 0, most = 0, at_drain[4] = { 0 }, k = 0; double began = ms(), first = 0;
  for (int i = from; i < count; i++) {
    if ((drains || flushes) && (i == 100 || i == 200 || i == 201)) { int before = n; if (drains) { IMFTransform_ProcessMessage(x, MFT_MESSAGE_COMMAND_DRAIN, 0); n = take(x, all, n); } else IMFTransform_ProcessMessage(x, MFT_MESSAGE_COMMAND_FLUSH, 0); at_drain[k++] = n - before; }
    HRESULT hr = give(x, &packets[i], i == from || (head_again && (i == 100 || i == 200 || i == 201)), 0); if (hr == MF_E_NOTACCEPTING) { n = take(x, all, n); hr = give(x, &packets[i], 0, 0); } if (FAILED(hr)) { printf("  %s: packet %d: %08lx\n", name, i, hr); break; }
    n = take(x, all, n); if (n && !first) first = ms() - began; if (i - from + 1 - n > most) most = i - from + 1 - n; }
  IMFTransform_ProcessMessage(x, MFT_MESSAGE_NOTIFY_END_OF_STREAM, 0); IMFTransform_ProcessMessage(x, MFT_MESSAGE_COMMAND_DRAIN, 0); n = take(x, all, n);
  if (!plains) { memcpy(plain, all, sizeof all); plains = n; } int same = 0, other = 0, missing = 0, back = 0, first_other = -1; for (int i = 1; i < n; i++) back += all[i].time <= all[i - 1].time;
  for (int i = 0; i < plains; i++) { int j = 0; while (j < n && all[j].time != plain[i].time) j++; if (j == n) missing++; else if (all[j].sum == plain[i].sum) same++; else { other++; if (first_other < 0) first_other = i; } }
  printf("  %s: %d packets, %d pictures in %.0f ms, the first after %.0f, at most %d behind; %d as in the plain way, %d others (from picture %d on), %d missing, %d not in order; at the breaks came %d %d %d\n", name, count - from, n, ms() - began, first, most, same, other, first_other, missing, back, at_drain[0], at_drain[1], at_drain[2]); IMFTransform_Release(x);
}
int main(int c, char **v) {
  setvbuf(stdout, 0, _IONBF, 0); CoInitializeEx(0, COINIT_MULTITHREADED); MFStartup(MF_VERSION, MFSTARTUP_FULL); WCHAR file[MAX_PATH]; MultiByteToWideChar(CP_UTF8, 0, v[1], -1, file, MAX_PATH); read_all(file); int keys = 0; for (int i = 0; i < count; i++) keys += packets[i].key;
  int back = 0; for (int i = 1; i < count; i++) back += packets[i].time < packets[i - 1].time; printf("%s: %ux%u, %d packets, %d of them stand alone, %d show before the one before them; head %u bytes: ", v[1], wide, high, count, keys, back, heads); for (UINT32 i = 0; i < heads && i < 48; i++) printf("%02x", head[i]); printf("\n  the first packet: "); for (DWORD i = 0; i < 16 && count; i++) printf("%02x", packets[0].at[i]); printf("\n");
  way("plain", 0, 0, 0, 0, 0); way("asked for all at 100, 200 and 201", 0, 1, 0, 0, 0); way("the same, and the head again after that", 0, 1, 1, 0, 0); way("flushed there", 0, 0, 0, 1, 0); way("for calls", 1, 0, 0, 0, 0); way("for calls, asked for all there", 1, 1, 0, 0, 0);
  printf("  packets as MP4 has them: "); made(0, 1); printf("\n"); return 0;
}
