// Whether Microsoft's decoder for H.264 and Direct3D 11 work in a process that is locked in, and how far that can go: jail FILE.mp4 starts itself in four kinds of jails, hands the packets of the film over
// by a pipe, and says what came out. The jails are those of appcontainer.blood.
#define COBJMACROS
#define INITGUID
#include <windows.h>
#include <userenv.h>
#include <d3d11.h>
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
#pragma comment(lib, "userenv.lib")
#pragma comment(lib, "advapi32.lib")
#pragma comment(lib, "strmiids.lib")
DEFINE_GUID(CLSID_H264, 0x62CE7E72, 0x4C71, 0x4D20, 0xB1, 0x5D, 0x45, 0x28, 0x31, 0xA8, 0x7D, 0x9D);
static double ms(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
static double per_ms(void) { ULONG64 a, b; QueryThreadCycleTime(GetCurrentThread(), &a); double t = ms(); while (ms() < t + 200) {} QueryThreadCycleTime(GetCurrentThread(), &b); return (b - a) / (ms() - t); }
static int get(void *to, DWORD n) { HANDLE in = GetStdHandle(STD_INPUT_HANDLE); char *p = to; while (n) { DWORD r; if (!ReadFile(in, p, n, &r, 0) || !r) return 0; p += r; n -= r; } return 1; }
// --- The helper: no name of a file, no registry of its own, only what comes in and goes out.
static int help(void) {
  setvbuf(stdout, 0, _IONBF, 0); double each = per_ms(), t = ms(); HRESULT hr;
  printf("    it runs; Media Foundation %08lx", hr = MFStartup(MF_VERSION, MFSTARTUP_LITE)); HMODULE lib = LoadLibraryExW(L"msmpeg2vdec.dll", 0, LOAD_LIBRARY_SEARCH_SYSTEM32); printf(", the library %s (%lu)", lib ? "loads" : "DOESN'T LOAD", lib ? 0 : GetLastError());
  IMFTransform *x = 0; if (lib) { HRESULT(WINAPI * make)(REFCLSID, REFIID, void **) = (void *)GetProcAddress(lib, "DllGetClassObject"); IClassFactory *f = 0; hr = make ? make(&CLSID_H264, &IID_IClassFactory, (void **)&f) : -1; if (f) hr = IClassFactory_CreateInstance(f, 0, &IID_IMFTransform, (void **)&x); printf(", the decoder %08lx", hr); }
  // A device of Direct3D 11: of a card, and the one that only calculates.
  D3D_FEATURE_LEVEL level; ID3D11Device *card = 0, *warp = 0; HRESULT(WINAPI * device)(void *, int, HMODULE, UINT, const void *, UINT, UINT, ID3D11Device **, D3D_FEATURE_LEVEL *, void *) = 0; HMODULE d3d = LoadLibraryExW(L"d3d11.dll", 0, LOAD_LIBRARY_SEARCH_SYSTEM32); if (d3d) device = (void *)GetProcAddress(d3d, "D3D11CreateDevice");
  if (device) { HRESULT a = device(0, D3D_DRIVER_TYPE_HARDWARE, 0, 0x820, 0, 0, 7, &card, &level, 0), a2 = device(0, D3D_DRIVER_TYPE_HARDWARE, 0, 0x20, 0, 0, 7, &card, &level, 0), b = device(0, D3D_DRIVER_TYPE_WARP, 0, 0x20, 0, 0, 7, &warp, &level, 0); printf("; Direct3D: a card with films %08lx, without %08lx, one that calculates %08lx", a, a2, b); } else printf("; no Direct3D (%lu)", GetLastError());
  if (x && warp) { IMFDXGIDeviceManager *m = 0; UINT token; hr = MFCreateDXGIDeviceManager(&token, &m); if (m) { hr = IMFDXGIDeviceManager_ResetDevice(m, (IUnknown *)warp, token); HRESULT set = IMFTransform_ProcessMessage(x, MFT_MESSAGE_SET_D3D_MANAGER, (ULONG_PTR)m); printf("; the decoder with that device %08lx/%08lx", hr, set); if (FAILED(set)) IMFTransform_ProcessMessage(x, MFT_MESSAGE_SET_D3D_MANAGER, 0); } }
  printf("; ready after %.0f ms\n", ms() - t); if (!x) return 3;
  IMFAttributes *a = 0; if (SUCCEEDED(IMFTransform_GetAttributes(x, &a))) IMFAttributes_SetUINT32(a, &CODECAPI_AVLowLatencyMode, 0);
  UINT32 size[2]; if (!get(size, 8)) return 4; IMFMediaType *in, *out; MFCreateMediaType(&in); IMFMediaType_SetGUID(in, &MF_MT_MAJOR_TYPE, &MFMediaType_Video); IMFMediaType_SetGUID(in, &MF_MT_SUBTYPE, &MFVideoFormat_H264); IMFMediaType_SetUINT64(in, &MF_MT_FRAME_SIZE, (UINT64)size[0] << 32 | size[1]); hr = IMFTransform_SetInputType(x, 0, in, 0); printf("    input %08lx", hr);
  for (DWORD i = 0; SUCCEEDED(IMFTransform_GetOutputAvailableType(x, 0, i, &out)); i++) { GUID g; IMFMediaType_GetGUID(out, &MF_MT_SUBTYPE, &g); if (IsEqualGUID(&g, &MFVideoFormat_NV12)) { hr = IMFTransform_SetOutputType(x, 0, out, 0); break; } } printf(", output %08lx", hr);
  IMFTransform_ProcessMessage(x, MFT_MESSAGE_NOTIFY_BEGIN_STREAMING, 0); ULONG64 c0, c1; QueryProcessCycleTime(GetCurrentProcess(), &c0); double began = ms(), first = 0; int packets = 0, pictures = 0, held = 0, most = 0; unsigned sum = 0; LONGLONG last = -1; int back = 0;
  for (int over = 0; !over;) {
    struct { LONGLONG time; UINT32 bytes, zero; } h; if (!get(&h, sizeof h) || !h.bytes) { IMFTransform_ProcessMessage(x, MFT_MESSAGE_COMMAND_DRAIN, 0); over = 1; } else {
      IMFMediaBuffer *m; BYTE *p; MFCreateMemoryBuffer(h.bytes, &m); IMFMediaBuffer_Lock(m, &p, 0, 0); get(p, h.bytes); IMFMediaBuffer_Unlock(m); IMFMediaBuffer_SetCurrentLength(m, h.bytes); IMFSample *s; MFCreateSample(&s); IMFSample_AddBuffer(s, m); IMFSample_SetSampleTime(s, h.time); hr = IMFTransform_ProcessInput(x, 0, s, 0); IMFSample_Release(s); IMFMediaBuffer_Release(m); if (FAILED(hr)) { printf(" packet %d: %08lx", packets, hr); return 5; } packets++; held++; if (held > most) most = held; }
    for (;;) {
      MFT_OUTPUT_STREAM_INFO info; IMFTransform_GetOutputStreamInfo(x, 0, &info); MFT_OUTPUT_DATA_BUFFER o = { 0 }; IMFSample *s = 0; if (!(info.dwFlags & MFT_OUTPUT_STREAM_PROVIDES_SAMPLES)) { IMFMediaBuffer *m; MFCreateAlignedMemoryBuffer(info.cbSize, 63, &m); MFCreateSample(&s); IMFSample_AddBuffer(s, m); IMFMediaBuffer_Release(m); o.pSample = s; }
      DWORD status; hr = IMFTransform_ProcessOutput(x, 0, 1, &o, &status);
      if (hr == MF_E_TRANSFORM_STREAM_CHANGE) { if (s) IMFSample_Release(s); for (DWORD i = 0; SUCCEEDED(IMFTransform_GetOutputAvailableType(x, 0, i, &out)); i++) { GUID g; IMFMediaType_GetGUID(out, &MF_MT_SUBTYPE, &g); if (IsEqualGUID(&g, &MFVideoFormat_NV12)) { IMFTransform_SetOutputType(x, 0, out, 0); break; } } continue; }
      if (FAILED(hr)) { if (s) IMFSample_Release(s); if (hr != MF_E_TRANSFORM_NEED_MORE_INPUT) printf(" output: %08lx", hr); break; }
      IMFMediaBuffer *m; IMFSample_ConvertToContiguousBuffer(o.pSample, &m); BYTE *p; DWORD n; IMFMediaBuffer_Lock(m, &p, 0, &n); for (DWORD i = 0; i < n; i += 4096) sum = sum * 31 + p[i]; IMFMediaBuffer_Unlock(m); IMFMediaBuffer_Release(m); LONGLONG at; IMFSample_GetSampleTime(o.pSample, &at); if (at <= last) back++; last = at; IMFSample_Release(o.pSample); held--; if (!pictures++) first = ms() - began;
    }
  }
  QueryProcessCycleTime(GetCurrentProcess(), &c1); printf("; %d packets in, %d pictures out in %.0f ms, the first after %.0f, at most %d packets ahead of their pictures, %d out of order; %.2f ms of the processor each, sum %08x\n", packets, pictures, ms() - began, first, most, back, (c1 - c0) / each / (pictures ? pictures : 1), sum); return 0;
}
// --- The one that starts it.
static void feed(HANDLE to, const WCHAR *file) {
  IMFSourceReader *r = 0; if (FAILED(MFCreateSourceReaderFromURL(file, 0, &r))) { printf("no reader\n"); return; } IMFMediaType *t; IMFSourceReader_GetNativeMediaType(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, &t); IMFSourceReader_SetCurrentMediaType(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, t);
  UINT64 both = 0; IMFMediaType_GetUINT64(t, &MF_MT_FRAME_SIZE, &both); UINT32 size[2] = { (UINT32)(both >> 32), (UINT32)both }; DWORD w; WriteFile(to, size, 8, &w, 0); BYTE *head = 0; UINT32 heads = 0; IMFMediaType_GetAllocatedBlob(t, &MF_MT_MPEG_SEQUENCE_HEADER, &head, &heads);
  for (int k = 0;; k++) { DWORD flags; LONGLONG at; IMFSample *s = 0; if (FAILED(IMFSourceReader_ReadSample(r, MF_SOURCE_READER_FIRST_VIDEO_STREAM, 0, 0, &flags, &at, &s)) || flags & MF_SOURCE_READERF_ENDOFSTREAM) break; if (!s) continue; IMFMediaBuffer *m; IMFSample_ConvertToContiguousBuffer(s, &m); BYTE *p; DWORD n; IMFMediaBuffer_Lock(m, &p, 0, &n);
    UINT32 more = k ? 0 : heads; struct { LONGLONG time; UINT32 bytes, zero; } h = { at, n + more, 0 }; if (!WriteFile(to, &h, sizeof h, &w, 0) || (more && !WriteFile(to, head, more, &w, 0)) || !WriteFile(to, p, n, &w, 0)) { printf("    it stopped listening at packet %d (%lu)\n", k, GetLastError()); break; } IMFMediaBuffer_Unlock(m); IMFMediaBuffer_Release(m); IMFSample_Release(s); }
}
static HANDLE ending; static DWORD WINAPI end_late(void *x) { Sleep(25000); printf("    IT HANGS, and is ended after 25 s\n"); TerminateProcess(ending, 9); return 0; }
static void run(const char *name, const WCHAR *file, int container, int less, DWORD64 policy) {
  printf("  %s:\n", name); fflush(stdout); SECURITY_ATTRIBUTES sa = { sizeof sa, 0, TRUE }; HANDLE in, to; CreatePipe(&in, &to, &sa, 1 << 20); SetHandleInformation(to, HANDLE_FLAG_INHERIT, 0);
  SIZE_T n = 0; InitializeProcThreadAttributeList(0, 5, 0, &n); LPPROC_THREAD_ATTRIBUTE_LIST list = malloc(n); InitializeProcThreadAttributeList(list, 5, 0, &n); SECURITY_CAPABILITIES caps = { 0 }; DWORD one = 1;
  if (container) { WCHAR who[40]; swprintf(who, 40, L"hemo-jail-%u-%u", GetCurrentProcessId(), (UINT)GetTickCount()); HRESULT hr = CreateAppContainerProfile(who, who, who, 0, 0, &caps.AppContainerSid); if (FAILED(hr)) printf("    no container %08lx\n", hr); UpdateProcThreadAttribute(list, 0, PROC_THREAD_ATTRIBUTE_SECURITY_CAPABILITIES, &caps, sizeof caps, 0, 0); if (less) UpdateProcThreadAttribute(list, 0, PROC_THREAD_ATTRIBUTE_ALL_APPLICATION_PACKAGES_POLICY, &one, 4, 0, 0); }
  if (policy) UpdateProcThreadAttribute(list, 0, PROC_THREAD_ATTRIBUTE_MITIGATION_POLICY, &policy, 8, 0, 0); if (container) UpdateProcThreadAttribute(list, 0, PROC_THREAD_ATTRIBUTE_CHILD_PROCESS_POLICY, &one, 4, 0, 0);
  STARTUPINFOEXW s = { { sizeof s } }; s.StartupInfo.dwFlags = STARTF_USESTDHANDLES; s.StartupInfo.hStdInput = in; s.StartupInfo.hStdOutput = s.StartupInfo.hStdError = GetStdHandle(STD_OUTPUT_HANDLE); s.lpAttributeList = list; PROCESS_INFORMATION p; WCHAR me[MAX_PATH], words[] = L"jail --help-it"; GetModuleFileNameW(0, me, MAX_PATH);
  if (!CreateProcessW(me, words, 0, 0, TRUE, EXTENDED_STARTUPINFO_PRESENT, 0, L"C:\\Windows", &s.StartupInfo, &p)) { printf("    it doesn't start: %lu\n", GetLastError()); CloseHandle(in); CloseHandle(to); return; }
  CloseHandle(in); ending = p.hProcess; HANDLE watch = CreateThread(0, 0, end_late, 0, 0, 0); feed(to, file); CloseHandle(to); DWORD code; WaitForSingleObject(p.hProcess, 60000); TerminateThread(watch, 0); GetExitCodeProcess(p.hProcess, &code); if (code) printf("    ended with %08lx\n", code);
}
int main(int c, char **v) {
  setvbuf(stdout, 0, _IONBF, 0); if (c > 1 && !strcmp(v[1], "--help-it")) return help(); CoInitializeEx(0, COINIT_MULTITHREADED); MFStartup(MF_VERSION, MFSTARTUP_FULL); WCHAR file[MAX_PATH]; MultiByteToWideChar(CP_UTF8, 0, v[1], -1, file, MAX_PATH);
  DWORD64 page = 0x1111111111111105, no_code = (DWORD64)1 << 36, win32k = (DWORD64)1 << 28, microsoft = (DWORD64)1 << 44;
  run("no jail", file, 0, 0, 0); run("as a page: a container of the lesser kind, with all policies", file, 1, 1, page); run("the same, and it may call the graphics half of the kernel", file, 1, 1, page & ~win32k); run("the same, and make code", file, 1, 1, page & ~win32k & ~no_code);
  run("the same in a usual container, as programs of the Store have", file, 1, 0, page & ~win32k & ~no_code); run("the same, and take in libraries that aren't Microsoft's, as drivers are", file, 1, 0, page & ~win32k & ~no_code & ~microsoft); return 0;
}
