// How long Windows takes for what the browser asks it before the first request goes out, each in a new process: asks WHAT TIMES [PAUSE].
#define _WIN32_WINNT 0x0A00
#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>
#include <windows.h>
#include <winhttp.h>
#include <wincrypt.h>
#include <stdio.h>
#include <string.h>
#pragma comment(lib, "ws2_32.lib")
#pragma comment(lib, "iphlpapi.lib")
#pragma comment(lib, "crypt32.lib")
static double now(void) { LARGE_INTEGER t, f; QueryPerformanceCounter(&t); QueryPerformanceFrequency(&f); return t.QuadPart * 1000.0 / f.QuadPart; }
typedef BOOL (WINAPI *Config)(WINHTTP_CURRENT_USER_IE_PROXY_CONFIG *);
static HANDLE done; static DWORD how; static void CALLBACK heard(HINTERNET h, DWORD_PTR c, DWORD what, void *info, DWORD size) { how = what; SetEvent(done); }
static void seek(const wchar_t *place) {
  HMODULE w = LoadLibraryW(L"winhttp.dll"); HINTERNET (WINAPI *open)(LPCWSTR, DWORD, LPCWSTR, LPCWSTR, DWORD) = (void *)GetProcAddress(w, "WinHttpOpen"); DWORD (WINAPI *maker)(HINTERNET, HINTERNET *) = (void *)GetProcAddress(w, "WinHttpCreateProxyResolver"); DWORD (WINAPI *ask)(HINTERNET, PCWSTR, WINHTTP_AUTOPROXY_OPTIONS *, DWORD_PTR) = (void *)GetProcAddress(w, "WinHttpGetProxyForUrlEx"); WINHTTP_STATUS_CALLBACK (WINAPI *set)(HINTERNET, WINHTTP_STATUS_CALLBACK, DWORD, DWORD_PTR) = (void *)GetProcAddress(w, "WinHttpSetStatusCallback");
  done = CreateEventW(0, 0, 0, 0); HINTERNET s = open(0, 1, 0, 0, WINHTTP_FLAG_ASYNC), r = 0; set(s, heard, WINHTTP_CALLBACK_FLAG_REQUEST_ERROR | WINHTTP_CALLBACK_FLAG_GETPROXYFORURL_COMPLETE, 0); maker(s, &r); WINHTTP_AUTOPROXY_OPTIONS o = { 0 }; o.dwFlags = WINHTTP_AUTOPROXY_AUTO_DETECT; o.dwAutoDetectFlags = 3; DWORD e = ask(r, place, &o, 0); if (e == 997) WaitForSingleObject(done, 60000); printf("(said %lx) ", e == 997 ? how : e);
}
int main(int n, char **a) {
  int times = atoi(a[2]), pause = n > 3 ? atoi(a[3]) : 0; printf("  %-26s", a[1]);
  for (int i = 0; i < times; i++) { double t = now();
    if (!strcmp(a[1], "proxies")) { HMODULE w = LoadLibraryExW(L"winhttp.dll", 0, 0x800); double t1 = now(); WINHTTP_CURRENT_USER_IE_PROXY_CONFIG c = { 0 }; BOOL ok = ((Config)GetProcAddress(w, "WinHttpGetIEProxyConfigForCurrentUser"))(&c); if (!i) printf("(library %.0f, looks by itself %d, script %d, server %d) ", t1 - t, ok ? c.fAutoDetect : -1, !!c.lpszAutoConfigUrl, !!c.lpszProxy); }
    else if (!strcmp(a[1], "wpad")) seek(L"http://a.example/");
    else if (!strcmp(a[1], "name")) { WSADATA d; WSAStartup(0x202, &d); ADDRINFOW *r = 0; int e = GetAddrInfoW(L"example.com", 0, 0, &r); if (!i) printf("(%d) ", e); if (r) FreeAddrInfoW(r); }
    else if (!strcmp(a[1], "addresses")) { ULONG size = 200000; void *b = malloc(size); GetAdaptersAddresses(AF_UNSPEC, 0, 0, b, &size); free(b); }
    else if (!strcmp(a[1], "roots")) { const wchar_t *all[] = { L"ROOT", L"Disallowed" }; int count = 0; for (int k = 0; k < 2; k++) { HCERTSTORE s = CertOpenStore(CERT_STORE_PROV_SYSTEM_W, 0, 0, CERT_SYSTEM_STORE_CURRENT_USER | CERT_STORE_READONLY_FLAG, all[k]); PCCERT_CONTEXT c = 0; while (s && (c = CertEnumCertificatesInStore(s, c))) count++; if (s) CertCloseStore(s, 0); } if (!i) printf("(%d) ", count); }
    printf("%.0f ", now() - t); fflush(stdout); if (pause) Sleep(pause); }
  puts("ms"); return 0;
}
