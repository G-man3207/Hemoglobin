// native.exe KIND SCALE [dark]: the 28 lines of px-native.html as Windows itself draws them, without a frame, at 100,60 of the screen (times SCALE): "new" as Settings and other WinUI programs do (DirectWrite, Segoe UI
// Variable in the size of its own axis, shades of grey), "old" as GDI does for older programs and lists (Segoe UI, ClearType). For numbers: px-page/letters.py FILE.png OURS.png SCALE
#include <windows.h>
#include <d2d1.h>
#include <dwrite_3.h>
#include <stdio.h>
#include <string>
#pragma comment(lib, "d2d1.lib")
#pragma comment(lib, "dwrite.lib")
#pragma comment(lib, "user32.lib")
#pragma comment(lib, "gdi32.lib")
static const wchar_t *WORDS[] = { L"Home Recent Starred Network Trash Documents Reports Letters New Folder Properties Open in Terminal Select All Paste", L"General Appearance Wi-Fi Bluetooth About Software Update Storage Applications Desktop Downloads AirDrop Recents New Finder Window Get Info", L"System Display Sound Notifications Bluetooth & devices Network & internet This PC Gallery Pictures Sort by View Refresh Cut Copy Rename" };
static const wchar_t *SIZES[] = { L"11", L"12", L"13", L"14", L"14.6667", L"15", L"16" };
static bool dark, is_new; static float scale;
static void check(HRESULT r, const char *what) { if (FAILED(r)) { printf("%s: %08lx\n", what, r); fflush(stdout); ExitProcess(1); } }
static void by_dwrite(HWND w) {
  ID2D1Factory *f; check(D2D1CreateFactory(D2D1_FACTORY_TYPE_SINGLE_THREADED, &f), "D2D1CreateFactory"); RECT r; GetClientRect(w, &r); ID2D1HwndRenderTarget *t;
  check(f->CreateHwndRenderTarget(D2D1::RenderTargetProperties(D2D1_RENDER_TARGET_TYPE_DEFAULT, D2D1::PixelFormat(), 96 * scale, 96 * scale), D2D1::HwndRenderTargetProperties(w, D2D1::SizeU(r.right, r.bottom)), &t), "CreateHwndRenderTarget");
  IDWriteFactory6 *d; check(DWriteCreateFactory(DWRITE_FACTORY_TYPE_SHARED, __uuidof(IDWriteFactory6), (IUnknown **)&d), "DWriteCreateFactory"); IDWriteFontCollection2 *all; check(d->GetSystemFontCollection(FALSE, DWRITE_FONT_FAMILY_MODEL_TYPOGRAPHIC, &all), "GetSystemFontCollection");
  UINT32 at; BOOL has; all->FindFamilyName(L"Segoe UI Variable", &at, &has); printf("Segoe UI Variable is %sthere\n", has ? "" : "NOT "); fflush(stdout);
  float to = dark ? 34 / 255.f : 1; ID2D1SolidColorBrush *b; t->BeginDraw(); t->Clear(D2D1::ColorF(to, to, to)); t->CreateSolidColorBrush(dark ? D2D1::ColorF(1, 1, 1) : D2D1::ColorF(0, 0, 0), &b); t->SetTextAntialiasMode(D2D1_TEXT_ANTIALIAS_MODE_GRAYSCALE);
  float y = 10; for (auto size : SIZES) for (int bold = 0; bold < 2; bold++) for (int i = 0; i < (bold ? 1 : 3); i++, y += 22) {
    DWRITE_FONT_AXIS_VALUE weight = { DWRITE_FONT_AXIS_TAG_WEIGHT, bold ? 600.f : 400.f }; IDWriteTextFormat3 *form; check(d->CreateTextFormat(L"Segoe UI Variable", all, &weight, 1, (float)_wtof(size), L"en-us", &form), "CreateTextFormat"); form->SetAutomaticFontAxes(DWRITE_AUTOMATIC_FONT_AXES_OPTICAL_SIZE); form->SetWordWrapping(DWRITE_WORD_WRAPPING_NO_WRAP);
    std::wstring text = std::wstring(size) + L"px " + WORDS[i]; IDWriteTextLayout *l; check(d->CreateTextLayout(text.c_str(), (UINT32)text.size(), form, 4000, 22, &l), "CreateTextLayout"); t->DrawTextLayout(D2D1::Point2F(10, y), l, b); }
  check(t->EndDraw(), "EndDraw");
}
static void by_gdi(HWND w) {
  HDC dc = GetDC(w); RECT r; GetClientRect(w, &r); HBRUSH b = CreateSolidBrush(dark ? RGB(34, 34, 34) : RGB(255, 255, 255)); FillRect(dc, &r, b); SetTextColor(dc, dark ? RGB(255, 255, 255) : RGB(0, 0, 0)); SetBkMode(dc, TRANSPARENT);
  float y = 10; for (auto size : SIZES) for (int bold = 0; bold < 2; bold++) for (int i = 0; i < (bold ? 1 : 3); i++, y += 22) {
    HFONT f = CreateFontW(-(int)(_wtof(size) * scale + 0.5), 0, 0, 0, bold ? 600 : 400, 0, 0, 0, DEFAULT_CHARSET, 0, 0, CLEARTYPE_QUALITY, 0, L"Segoe UI"); SelectObject(dc, f); std::wstring text = std::wstring(size) + L"px " + WORDS[i]; TextOutW(dc, (int)(10 * scale), (int)(y * scale), text.c_str(), (int)text.size()); }
  GdiFlush();
}
static LRESULT CALLBACK hear(HWND w, UINT m, WPARAM a, LPARAM b) { if (m == WM_PAINT) { PAINTSTRUCT p; BeginPaint(w, &p); EndPaint(w, &p); if (is_new) by_dwrite(w); else by_gdi(w); return 0; } if (m == WM_DESTROY) PostQuitMessage(0); return DefWindowProcW(w, m, a, b); }
int main(int n, char **all) {
  SetProcessDpiAwarenessContext(DPI_AWARENESS_CONTEXT_PER_MONITOR_AWARE_V2); is_new = all[1][0] == 'n'; scale = (float)atof(all[2]); dark = n > 3;
  WNDCLASSW k = {}; k.lpfnWndProc = hear; k.lpszClassName = L"NativeLetters"; k.hInstance = GetModuleHandleW(0); k.hCursor = LoadCursorW(0, (LPCWSTR)IDC_ARROW); RegisterClassW(&k);
  HWND w = CreateWindowExW(WS_EX_TOPMOST, L"NativeLetters", L"Letters", WS_POPUP | WS_VISIBLE, (int)(100 * scale), (int)(60 * scale), (int)(1200 * scale), (int)(700 * scale), 0, 0, k.hInstance, 0); if (!w) { printf("no window %lu\n", GetLastError()); return 1; }
  MSG m; while (GetMessageW(&m, 0, 0, 0) > 0) DispatchMessageW(&m); return 0;
}
