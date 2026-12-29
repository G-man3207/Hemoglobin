// What the calls cost that the process with our windows makes for each key and each picture: microseconds for one, in the middle of many.
#include <winsock2.h>
#include <windows.h>
#include <dwmapi.h>
#include <stdio.h>
#include <stdlib.h>
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
#pragma comment(lib, "dwmapi.lib")
#pragma comment(lib, "ws2_32.lib")
static double freq; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart / freq; } static int by(const void *a, const void *b) { double d = *(double *)a - *(double *)b; return d < 0 ? -1 : d > 0; }
#define EACH(name, times, ...) { static double l[20000]; for (int i = 0; i < 300; i++) { double t = now(); for (int k = 0; k < times; k++) { __VA_ARGS__; } l[i] = (now() - t) / times; Sleep(0); } qsort(l, 300, 8, by); printf("  %-46s %7.2f in the middle, %7.2f for nine tenths\n", name, l[150], l[270]); }
#define FROM_REST(name, ...) { static double l[200]; for (int i = 0; i < 60; i++) { Sleep(60); double t = now(); __VA_ARGS__; l[i] = now() - t; } qsort(l, 60, 8, by); printf("  %-46s %7.2f in the middle, %7.2f for nine tenths, each after 60 ms of rest\n", name, l[30], l[54]); }
static LRESULT CALLBACK proc(HWND w, UINT m, WPARAM a, LPARAM b) { return DefWindowProcA(w, m, a, b); }
static DWORD WINAPI eat(void *s) { char b[4096]; while (recv((SOCKET)s, b, sizeof b, 0) > 0); return 0; }
static DWORD WINAPI idle(void *x) { MSG m; while (GetMessageA(&m, 0, 0, 0) > 0); return 0; }
int main(void) {
  LARGE_INTEGER q; QueryPerformanceFrequency(&q); freq = q.QuadPart / 1e6; WSADATA d; WSAStartup(0x202, &d); WNDCLASSA c = { 0, proc, 0, 0, GetModuleHandleA(0), 0, 0, 0, 0, "calls" }; RegisterClassA(&c); HWND w = CreateWindowExA(0, "calls", "", WS_POPUP | WS_VISIBLE, 100, 100, 1200, 800, 0, 0, c.hInstance, 0); LoadLibraryA("dwmapi.dll");
  BITMAPINFO b = { { 40, 1200, -800, 1, 32 } }; void *bits; HDC s = GetDC(0), m = CreateCompatibleDC(s); SelectObject(m, CreateDIBSection(s, &b, 0, &bits, 0, 0)); DWORD thread; CreateThread(0, 0, idle, 0, 0, &thread); Sleep(300);
  SOCKET l = socket(AF_INET, SOCK_STREAM, 0), one = WSASocketW(AF_INET, SOCK_STREAM, 0, 0, 0, WSA_FLAG_OVERLAPPED), two; struct sockaddr_in a = { AF_INET }; a.sin_addr.s_addr = htonl(INADDR_LOOPBACK); int n = sizeof a; bind(l, (struct sockaddr *)&a, n); getsockname(l, (struct sockaddr *)&a, &n); listen(l, 1); connect(one, (struct sockaddr *)&a, n); two = accept(l, 0, 0); CreateThread(0, 0, eat, (void *)two, 0, 0);
  char text[120] = { 0 }; BYTE keys[256] = { 0 }; WCHAR into[8]; DWM_TIMING_INFO t = { sizeof t }; UINT lines;
  EACH("a function by its name (module, then address)", 100, GetProcAddress(GetModuleHandleW(L"user32.dll"), "GetKeyState"))
  EACH("GetWindowLongPtrW", 100, GetWindowLongPtrW(w, GWLP_USERDATA))
  EACH("GetKeyState", 100, GetKeyState(0x10))
  EACH("ToUnicodeEx", 20, ToUnicodeEx('M', 50, keys, into, 8, 4, GetKeyboardLayout(0)))
  EACH("SystemParametersInfoW, lines of the wheel", 20, SystemParametersInfoW(0x68, 0, &lines, 0))
  EACH("CreateEventW and CloseHandle", 20, CloseHandle(CreateEventW(0, 1, 0, 0)))
  EACH("PostThreadMessageW", 20, PostThreadMessageW(thread, 0x8000, 0, 0))
  EACH("WriteFile to a socket with an event of its own", 5, OVERLAPPED o = { 0 }; o.hEvent = CreateEventW(0, 1, 0, 0); DWORD got; if (!WriteFile((HANDLE)one, text, sizeof text, 0, &o)) GetOverlappedResult((HANDLE)one, &o, &got, 1); CloseHandle(o.hEvent))
  EACH("send on the same socket", 5, send(one, text, sizeof text, 0))
  EACH("DwmGetCompositionTimingInfo", 5, DwmGetCompositionTimingInfo(0, &t))
  EACH("GetDC and ReleaseDC", 20, HDC h = GetDC(w); ReleaseDC(w, h))
  EACH("a small picture: GetDC, BitBlt, ReleaseDC, Flush", 5, HDC h = GetDC(w); BitBlt(h, 10, 10, 60, 70, m, 10, 10, SRCCOPY); ReleaseDC(w, h); GdiFlush())
  FROM_REST("a function by its name", GetProcAddress(GetModuleHandleW(L"user32.dll"), "GetKeyState"))
  FROM_REST("WriteFile to a socket with an event of its own", OVERLAPPED o = { 0 }; o.hEvent = CreateEventW(0, 1, 0, 0); DWORD got; if (!WriteFile((HANDLE)one, text, sizeof text, 0, &o)) GetOverlappedResult((HANDLE)one, &o, &got, 1); CloseHandle(o.hEvent))
  FROM_REST("send on the same socket", send(one, text, sizeof text, 0))
  FROM_REST("DwmGetCompositionTimingInfo", DwmGetCompositionTimingInfo(0, &t))
  FROM_REST("a small picture", HDC h = GetDC(w); BitBlt(h, 10, 10, 60, 70, m, 10, 10, SRCCOPY); ReleaseDC(w, h); GdiFlush())
  FROM_REST("ToUnicodeEx", ToUnicodeEx('M', 50, keys, into, 8, 4, GetKeyboardLayout(0)))
  return 0;
}
