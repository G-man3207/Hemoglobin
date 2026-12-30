// spy.exe FILE: a window that writes down which messages come to it while somebody writes with an input method, in their order: what each has to say, whether it was posted or sent, and at the end of a draft whether the final text waits already.
#define UNICODE
#include <windows.h>
#include <imm.h>
#include <stdio.h>
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "imm32.lib")
static FILE *out;
static const char *how(void) { return InSendMessage() ? "sent" : "posted"; }
static void text(HIMC c, DWORD which, const char *name) { WCHAR b[202]; char u[900]; LONG n = ImmGetCompositionStringW(c, which, b, 400); b[n > 0 ? n / 2 : 0] = 0; WideCharToMultiByte(CP_UTF8, 0, b, -1, u, sizeof u, 0, 0); fprintf(out, " %s '%s'", name, u); }
static LRESULT CALLBACK proc(HWND w, UINT m, WPARAM a, LPARAM b) {
  MSG n; HIMC c; BOOL there;
  switch (m) {
    case WM_KEYDOWN: fprintf(out, "  key %02x (%s)\n", (int)a, how()); return 0;
    case WM_KEYUP: if (a == VK_F9) { fprintf(out, "---\n"); fflush(out); } return 0;
    case WM_CHAR: fprintf(out, "  char %04x\n", (int)a); return 0;
    case WM_IME_SETCONTEXT: return DefWindowProcW(w, m, a, b & ~0x80000000LL);
    case WM_IME_STARTCOMPOSITION: fprintf(out, "  a draft begins (%s)\n", how()); return 0;
    case WM_IME_COMPOSITION: c = ImmGetContext(w); fprintf(out, "  composition %llx (%s):", (unsigned long long)b, how()); if (b & GCS_RESULTSTR) text(c, GCS_RESULTSTR, "final"); if (b & GCS_COMPSTR) text(c, GCS_COMPSTR, "draft"); if (!(b & (GCS_RESULTSTR | GCS_COMPSTR))) fprintf(out, " nothing"); fprintf(out, "\n"); ImmReleaseContext(w, c); return 0;
    case WM_IME_ENDCOMPOSITION: fprintf(out, "  the draft ends (%s)", how()); there = PeekMessageW(&n, w, WM_IME_COMPOSITION, WM_IME_COMPOSITION, PM_NOREMOVE); fprintf(out, there ? ", behind it waits a composition %llx\n" : ", nothing waits\n", there ? (unsigned long long)n.lParam : 0ULL); return 0;
    case WM_DESTROY: PostQuitMessage(0); return 0;
  }
  return DefWindowProcW(w, m, a, b);
}
int main(int n, char **all) {
  WNDCLASSW c = { 0 }; MSG m; out = fopen(all[1], "w"); c.lpfnWndProc = proc; c.hInstance = GetModuleHandleW(0); c.lpszClassName = L"Spy"; c.hCursor = LoadCursorW(0, IDC_ARROW); c.hbrBackground = (HBRUSH)6; RegisterClassW(&c);
  HWND w = CreateWindowW(L"Spy", L"Spy", WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, 600, 400, 0, 0, c.hInstance, 0); SetForegroundWindow(w); SetFocus(w); while (GetMessageW(&m, 0, 0, 0) > 0) { TranslateMessage(&m); DispatchMessageW(&m); fflush(out); } return 0;
}
