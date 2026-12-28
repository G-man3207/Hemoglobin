// layer.c: a film below a window's picture that has a hole, by Direct3D and DirectComposition, called by the places of the methods as user32/film.blood does. It says how long each step takes, whether the
// colours are right, whether film and window always move together, and whether anything of before flashes at the beginning and at the end. Needs a desktop.
#include <windows.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
typedef ULONG_PTR U; typedef HRESULT (*F)(void *, U, U, U, U, U, U, U);
#define M(o, slot, a, b, c, d, e, f) ((F)(*(void ***)(o))[slot])((void *)(o), (U)(a), (U)(b), (U)(c), (U)(d), (U)(e), (U)(f), 0)
#define WIDE 1000
#define HIGH 700
#define FW 1280
#define FH 720
static LARGE_INTEGER hz; static double now(void) { LARGE_INTEGER t; QueryPerformanceCounter(&t); return t.QuadPart * 1000.0 / hz.QuadPart; }
static GUID id(const char *s) { GUID g; unsigned a, b, c, d[8]; sscanf(s, "%8x-%4x-%4x-%2x%2x-%2x%2x%2x%2x%2x%2x", &a, &b, &c, d, d + 1, d + 2, d + 3, d + 4, d + 5, d + 6, d + 7); g.Data1 = a; g.Data2 = b; g.Data3 = c; for (int i = 0; i < 8; i++) g.Data4[i] = d[i]; return g; }
static void *get(const char *dll, const char *name) { void *f = GetProcAddress(LoadLibraryExA(dll, 0, 0x800), name); if (!f) printf("no %s\n", name); return f; }
static void *gone(void *o) { if (o) M(o, 2, 0, 0, 0, 0, 0, 0); return 0; }
static void *given(void *o, int slot, U a, U b, U c, U d) { void *x = 0; U all[5] = { a, b, c, d, 0 }; int n = 0; while (n < 4 && all[n] != ~(U)0) n++; U v[6] = { a, b, c, d, 0, 0 }; v[n] = (U)&x; for (int i = n + 1; i < 6; i++) v[i] = 0; HRESULT r = M(o, slot, v[0], v[1], v[2], v[3], v[4], v[5]); if (r < 0) { printf("method %d failed: %08lx\n", slot, (unsigned long)r); return 0; } return x; }
#define N (~(U)0)
static const char *SHADER =
  "Texture2D<float> y : register(t0), u : register(t1), v : register(t2); SamplerState s;"
  "float4 place(uint i : SV_VertexID, out float2 at : AT) : SV_Position { at = float2(i & 1, i >> 1) * 2; return float4(at * float2(2, -2) + float2(-1, 1), 0, 1); }"
  "float4 colour(float4 p : SV_Position, float2 at : AT) : SV_Target { float w, h; y.GetDimensions(w, h); float2 few = at + float2(0.5 / w, 0);"
  " float3 c = float3(y.Sample(s, at) * 255 - 16, u.Sample(s, few) * 255 - 128, v.Sample(s, few) * 255 - 128) / float3(219, 224, 224);"
  " return float4(c.x + 1.5748 * c.z, c.x - 0.18732427 * c.y - 0.46812427 * c.z, c.x + 1.8556 * c.y, 1); }";
static void *card, *hand, *table, *target, *root, *film, *over, *film_face, *over_face, *plane[3];
static BYTE *y, *u, *v; static DWORD *face; static HWND w;
static int kind = 1;
static int begin(void) {
  double t = now(); int level;
  HRESULT r = ((HRESULT(*)(void *, int, void *, UINT, void *, UINT, UINT, void **, int *, void **))get("d3d11.dll", "D3D11CreateDevice"))(0, kind, 0, 0x20, 0, 0, 7, &card, &level, &hand);
  printf("the card: %08lx, level %x, after %.1f ms\n", (unsigned long)r, level, now() - t); if (r < 0) return 0; t = now();
  void *vs, *ps; void *code[2], *wrong;
  for (int i = 0; i < 2; i++) { wrong = 0; r = ((HRESULT(*)(const void *, SIZE_T, const char *, void *, void *, const char *, const char *, UINT, UINT, void **, void **))get("d3dcompiler_47.dll", "D3DCompile"))(SHADER, strlen(SHADER), 0, 0, 0, i ? "colour" : "place", i ? "ps_4_0" : "vs_4_0", 0, 0, &code[i], &wrong);
    if (r < 0) { printf("%s\n", wrong ? (char *)((void *(*)(void *))(*(void ***)wrong)[3])(wrong) : "?"); return 0; } }
#define AT(b) ((U)((void *(*)(void *))(*(void ***)(b))[3])(b))
#define LONG_(b) ((U)((SIZE_T(*)(void *))(*(void ***)(b))[4])(b))
  vs = given(card, 12, AT(code[0]), LONG_(code[0]), 0, N); ps = given(card, 15, AT(code[1]), LONG_(code[1]), 0, N);
  printf("the shaders: %llu and %llu bytes, after %.1f ms\n", (unsigned long long)LONG_(code[0]), (unsigned long long)LONG_(code[1]), now() - t); t = now();
  // They stay where they are, as nobody else has this card's hand.
  M(hand, 11, vs, 0, 0, 0, 0, 0); M(hand, 9, ps, 0, 0, 0, 0, 0); M(hand, 24, 4, 0, 0, 0, 0, 0); gone(vs); gone(ps); gone(code[0]); gone(code[1]);
  void *view[3]; for (int i = 0; i < 3; i++) { UINT how[11] = { i ? FW / 2 : FW, i ? FH / 2 : FH, 1, 1, 61, 1, 0, 0, 8, 0, 0 }; plane[i] = given(card, 5, (U)how, 0, N, N); view[i] = given(card, 7, (U)plane[i], 0, N, N); }
  M(hand, 8, 0, 3, view, 0, 0, 0); for (int i = 0; i < 3; i++) gone(view[i]);
  GUID dxgi = id("54ec77fa-1377-44e6-8c32-88fd5f44c84c"), comp = id("C37EA93A-E7AA-450D-B16F-9746CB0407F3");
  void *by = given(card, 0, (U)&dxgi, N, N, N); r = ((HRESULT(*)(void *, GUID *, void **))get("dcomp.dll", "DCompositionCreateDevice"))(by, &comp, &table); gone(by);
  printf("the table: %08lx, after %.1f ms\n", (unsigned long)r, now() - t); if (r < 0) return 0; t = now();
  target = given(table, 6, (U)w, 1, N, N); root = given(table, 7, N, N, N, N); film = given(table, 7, N, N, N, N); over = given(table, 7, N, N, N, N);
  film_face = given(table, 8, FW, FH, 87, 3); over_face = given(table, 8, WIDE, HIGH, 87, 1);
  M(film, 15, film_face, 0, 0, 0, 0, 0); M(over, 15, over_face, 0, 0, 0, 0, 0); printf("linear: %08lx\n", (unsigned long)M(film, 11, 1, 0, 0, 0, 0, 0));
  printf("in line: %08lx %08lx\n", (unsigned long)M(root, 16, film, 0, 0, 0, 0, 0), (unsigned long)M(root, 16, over, 0, 0, 0, 0, 0)); M(target, 3, root, 0, 0, 0, 0, 0);
  printf("the rest after %.1f ms\n", now() - t); return 1;
}
static GUID texture; static POINT at;
static void *open_face(void *f, RECT *r) { void *t = 0; HRESULT h = M(f, 3, r, &texture, &t, &at, 0, 0); if (h < 0) printf("BeginDraw %08lx\n", (unsigned long)h); return t; }
static int draw_film(void) {
  M(hand, 48, plane[0], 0, 0, y, FW, 0); M(hand, 48, plane[1], 0, 0, u, FW / 2, 0); M(hand, 48, plane[2], 0, 0, v, FW / 2, 0);
  RECT all = { 0, 0, FW, FH }; void *t = open_face(film_face, &all); if (!t) return 0; void *goal = given(card, 9, (U)t, 0, N, N); float port[6] = { (float)at.x, (float)at.y, FW, FH, 0, 1 };
  M(hand, 44, 1, port, 0, 0, 0, 0); M(hand, 33, 1, &goal, 0, 0, 0, 0); M(hand, 13, 3, 0, 0, 0, 0, 0); M(hand, 33, 0, 0, 0, 0, 0, 0); gone(goal); gone(t); return M(film_face, 4, 0, 0, 0, 0, 0, 0) >= 0;
}
static int draw_over(RECT r) {
  void *t = open_face(over_face, &r); if (!t) return 0; UINT box[6] = { at.x, at.y, 0, at.x + r.right - r.left, at.y + r.bottom - r.top, 1 };
  M(hand, 48, t, 0, box, face + r.top * WIDE + r.left, WIDE * 4, 0); gone(t); return M(over_face, 4, 0, 0, 0, 0, 0, 0) >= 0;
}
static void place(int x, int yy, int wide, int high) { float m[6] = { wide / (float)FW, 0, 0, high / (float)FH, (float)x, (float)yy }; M(film, 8, m, 0, 0, 0, 0, 0); }
static HRESULT commit(void) { return M(table, 3, 0, 0, 0, 0, 0, 0); }
// The window's picture with the hole at that height: a line of pure green right above it, grey elsewhere, and a dark veil over its lowest 40 rows.
static void paint(int x, int top, int wide, int high) { for (int j = 0; j < HIGH; j++) for (int i = 0; i < WIDE; i++) { int in = i >= x && i < x + wide && j >= top && j < top + high; face[j * WIDE + i] = in ? (j >= top + high - 40 ? 0x80000000 : 0) : (j == top - 1 || j == top - 2) ? 0xFF00FF00 : 0xFFE0E0E0; } }
static void gdi(COLORREF c) { HDC d = GetDC(w); RECT r = { 0, 0, WIDE, HIGH }; HBRUSH b = CreateSolidBrush(c); FillRect(d, &r, b); DeleteObject(b); ReleaseDC(w, d); GdiFlush(); }
// What is on the screen, in the inner part of the window.
static DWORD *seen; static HDC own; static void look(void) { static HDC all; if (!all) { all = GetDC(0); own = CreateCompatibleDC(all); BITMAPINFOHEADER h = { 40, WIDE, -HIGH, 1, 32 }; SelectObject(own, CreateDIBSection(0, (BITMAPINFO *)&h, 0, (void **)&seen, 0, 0)); } POINT p = { 0, 0 }; ClientToScreen(w, &p); BitBlt(own, 0, 0, WIDE, HIGH, all, p.x, p.y, SRCCOPY); GdiFlush(); }
static DWORD pix(int x, int yy) { return seen[yy * WIDE + x] & 0xFFFFFF; }
static LRESULT CALLBACK heard(HWND h, UINT m, WPARAM a, LPARAM b) { if (m == WM_ERASEBKGND) return 1; return DefWindowProcA(h, m, a, b); }
static void breathe(int ms) { MSG m; double end = now() + ms; do { while (PeekMessageA(&m, 0, 0, 0, 1)) DispatchMessageA(&m); Sleep(1); } while (now() < end); }
static void fill(int patches) {
  // Eight stripes of known colours, all of BT.709 with brightness from 16 to 235: white, yellow, cyan, green, magenta, red, blue, black.
  static const BYTE C[8][3] = { { 235, 128, 128 }, { 219, 16, 138 }, { 188, 154, 16 }, { 173, 42, 26 }, { 78, 214, 230 }, { 63, 102, 240 }, { 32, 240, 118 }, { 16, 128, 128 } };
  for (int j = 0; j < FH; j++) for (int i = 0; i < FW; i++) y[j * FW + i] = patches ? C[i * 8 / FW][0] : 63; for (int j = 0; j < FH / 2; j++) for (int i = 0; i < FW / 2; i++) { u[j * FW / 2 + i] = patches ? C[i * 16 / FW][1] : 102; v[j * FW / 2 + i] = patches ? C[i * 16 / FW][2] : 240; }
}
static ULONGLONG cycles(HANDLE t) { ULONGLONG c; QueryThreadCycleTime(t, &c); return c; }
static ULONGLONG whole(void) { ULONGLONG c; QueryProcessCycleTime(GetCurrentProcess(), &c); return c; }
int main(int argc, char **argv) {
  QueryPerformanceFrequency(&hz); setvbuf(stdout, 0, _IONBF, 0); SetProcessDpiAwarenessContext((DPI_AWARENESS_CONTEXT)-4); texture = id("6f15aaf2-d208-4e89-9ab4-489535d34f9c");
  if (argc > 1) kind = atoi(argv[1]);
  { double t = now(); GUID g = id("770aae78-f26f-4dba-a829-253c83d1b387"); void *f = 0, *c = 0; ((HRESULT(*)(GUID *, void **))get("dxgi.dll", "CreateDXGIFactory1"))(&g, &f); double t1 = now(); BYTE d[400] = { 0 }; M(f, 12, 0, &c, 0, 0, 0, 0); M(c, 10, d, 0, 0, 0, 0, 0); printf("which card: %.1f ms for DXGI, %.1f more: %ls vendor %04x device %04x flags %u\n", t1 - t, now() - t1, (wchar_t *)d, *(UINT *)(d + 256), *(UINT *)(d + 260), *(UINT *)(d + 304)); gone(c); gone(f); }
  { // The same from the kernel's own list, by GDI: D3DKMTEnumAdapters2 and what D3DKMTQueryAdapterInfo says of the kind of each.
    double t = now(); struct { UINT n; void *all; } e = { 0 }; struct { UINT h; LUID l; ULONG sources; BOOL moves; } a[16]; memset(a, 0, sizeof a); long(*ask)(void *) = (void *)get("gdi32.dll", "D3DKMTEnumAdapters2"), (*what)(void *) = (void *)get("gdi32.dll", "D3DKMTQueryAdapterInfo"), (*leave)(void *) = (void *)get("gdi32.dll", "D3DKMTCloseAdapter");
    e.n = 16; e.all = a; long r = ask(&e); UINT bits[16] = { 0 }; for (UINT i = 0; i < e.n && r >= 0; i++) { struct { UINT h; int type; void *data; UINT size; } q = { a[i].h, 15, &bits[i], 4 }; what(&q); leave(&a[i].h); }
    printf("from the kernel: %.2f ms, %08lx, %u cards:", now() - t, r, e.n); for (UINT i = 0; i < e.n && i < 16; i++) printf(" %x (renders %u, displays %u, software %u)", bits[i], bits[i] & 1, bits[i] >> 1 & 1, bits[i] >> 2 & 1); printf("\n"); }
  WNDCLASSA c = { 0 }; c.lpfnWndProc = heard; c.lpszClassName = "layer"; c.hInstance = GetModuleHandleA(0); c.hCursor = LoadCursorA(0, IDC_ARROW); RegisterClassA(&c);
  RECT r = { 0, 0, WIDE, HIGH }; AdjustWindowRect(&r, WS_OVERLAPPEDWINDOW, 0); w = CreateWindowA("layer", "layer", WS_OVERLAPPEDWINDOW, 10, 10, r.right - r.left, r.bottom - r.top, 0, 0, c.hInstance, 0); ShowWindow(w, 5); SetWindowPos(w, (HWND)-1, 0, 0, 0, 0, 3); breathe(300);
  y = malloc(FW * FH); u = malloc(FW * FH / 4); v = malloc(FW * FH / 4); face = malloc(WIDE * HIGH * 4); fill(1); gdi(RGB(0, 0, 255)); breathe(500);
  double t = now(); if (!begin()) return 1;
  // THE BEGINNING. The film is drawn first, then the window's picture with its hole, and only the commit shows both. Before: blue, by GDI.
  paint(100, 100, 640, 360); RECT all = { 0, 0, WIDE, HIGH }; int ok = draw_film() && draw_over(all); place(100, 100, 640, 360); HRESULT h = commit(); printf("all is there after %.1f ms, %d, commit %08lx\n", now() - t, ok, (unsigned long)h);
  int odd = 0, blue = 0, there = 0; for (int i = 0; i < 40; i++) { look(); DWORD q = pix(20, 20), f = pix(120, 200); if (q == 0x0000FF && f == 0x0000FF) blue++; else if (q == 0xE0E0E0 && f != 0x0000FF && f != 0) there++; else { odd++; printf("  odd: %06lx %06lx\n", q, f); } breathe(8); }
  printf("the beginning: %d looks at what was there before, %d at the film, %d at something else\n", blue, there, odd);
  static const DWORD WANT[8] = { 0xFFFFFF, 0xFFFF00, 0x00FFFF, 0x00FF00, 0xFF00FF, 0xFF0000, 0x0000FF, 0 }; int worst = 0; printf("colours:");
  for (int i = 0; i < 8; i++) { DWORD g = pix(100 + 640 * (2 * i + 1) / 16, 200); int d = 0; for (int k = 0; k < 24; k += 8) d = max(d, abs((int)(g >> k & 255) - (int)(WANT[i] >> k & 255))); worst = max(worst, d); printf(" %06lx", g); } printf("; %d from what is right at the most\n", worst);
  printf("edges: left of the hole %06lx, its corner %06lx, its last pixel %06lx, right of that %06lx; under the veil %06lx (white by half)\n", pix(99, 200), pix(100, 100), pix(739, 419), pix(740, 419), pix(140, 440));
  SetWindowTextA(w, "shot"); breathe(1500);
  // MOVING: each step paints the window with the hole elsewhere and moves the film, in one commit. The film is all red, and right below the green line there may be nothing but red.
  fill(0); draw_film(); int apart = 0, looks = 0, tops[64] = { 0 }; double spent = 0; for (int i = 0; i < 240; i++) { int top = 40 + (i * 7) % 260; paint(100, top, 640, 360); double t0 = now(); draw_over(all); place(100, top, 640, 360); commit(); spent += now() - t0; ((HRESULT(*)(void))get("dwmapi.dll", "DwmFlush"))(); if (i % 2) continue;
    look(); looks++; int g = -1; for (int j = 0; j < HIGH - 1; j++) if (pix(300, j) == 0x00FF00) g = j; DWORD next = g < 0 ? 0 : pix(300, g + 1), last = g < 0 ? 0 : pix(300, g + 300), after = g < 0 ? 0 : pix(300, g + 362); int right = g > 0 && (next >> 16) > 240 && (next & 0xFFFF) < 0x1010 && (last >> 16) > 240 && after == 0xE0E0E0; if (!right) { if (apart++ < 5) printf("  apart: line at %d, then %06lx, %06lx, %06lx\n", g, next, last, after); } }
  printf("moving: %d looks, film and window apart in %d; %.2f ms for each step (the whole window goes to the card)\n", looks, apart, spent / 240);
  // PLAYING: sixty pictures a second, nothing else.
  fill(1); place(100, 100, 640, 360); paint(100, 100, 640, 360); draw_over(all); double begun = now(), mine = 0; HANDLE me; DuplicateHandle(GetCurrentProcess(), GetCurrentThread(), GetCurrentProcess(), &me, 0, 0, 2); ULONGLONG c0 = cycles(me), p0 = whole(); int n = 0; for (; n < 300; n++) { double t0 = now(); y[n] ^= 1; draw_film(); commit(); mine += now() - t0; ((HRESULT(*)(void))get("dwmapi.dll", "DwmFlush"))(); }
  double took = now() - begun; ULONGLONG c1 = cycles(me), p1 = whole(); double a0 = now(); ULONGLONG k0 = cycles(me); while (now() - a0 < 200); double per = (cycles(me) - k0) / (now() - a0);
  printf("playing %dx%d: %.1f pictures a second; %.2f ms for each until it is on its way; a second takes %.0f ms of this thread and %.0f of all others here (that is Windows itself where there is no card)\n", FW, FH, n * 1000 / took, mine / n, (c1 - c0) / per / took * 1000, ((p1 - p0) - (c1 - c0)) / per / took * 1000);
  // ONLY THE FILM CHANGES: does each picture of it come to the screen, and what does that take? 0: as above, 1: with the place of the film set anew, 2: and all orders sent to the card (Flush), 3: only that.
  for (int how = 0; how < 4; how++) { int came = 0, all_in_all = 60; double waited = 0; for (int k = 0; k < all_in_all; k++) { int want = k & 1; memset(y, want ? 200 : 40, FW * FH); memset(u, 128, FW * FH / 4); memset(v, 128, FW * FH / 4); draw_film(); if (how == 1 || how == 2) place(100, 100, 640, 360); if (how >= 2) M(hand, 111, 0, 0, 0, 0, 0, 0); commit();
      double t0 = now(); int right = 0; while (now() - t0 < 100) { look(); int c = pix(300, 200) & 255; if (want ? c > 180 : c < 60) { right = 1; break; } Sleep(1); } came += right; waited += now() - t0; }
    printf("only the film, %d: %d of %d pictures came, after %.1f ms\n", how, came, all_in_all, waited / all_in_all); }
  // THE END: GDI draws all of the window, and then the visuals go. Blue from the beginning may never show.
  gdi(RGB(255, 128, 0)); M(target, 3, 0, 0, 0, 0, 0, 0); h = commit(); void **out[] = { &over_face, &film_face, &over, &film, &root, &target, &table, &plane[0], &plane[1], &plane[2], &hand, &card }; for (int i = 0; i < 12; i++) *out[i] = gone(*out[i]);
  int orange = 0, still = 0; odd = 0; for (int i = 0; i < 40; i++) { look(); DWORD q = pix(20, 20), f = pix(120, 200); if (q == 0xFF8000 && f == 0xFF8000) orange++; else if (q == 0xE0E0E0) still++; else { odd++; printf("  odd: %06lx %06lx\n", q, f); } breathe(8); }
  printf("the end: %08lx, %d looks at the film, %d at what GDI drew, %d at something else\n", (unsigned long)h, still, orange, odd);
  // Once more from the start, as a film that begins again.
  t = now(); if (begin()) { fill(1); paint(100, 100, 640, 360); draw_film(); draw_over(all); place(100, 100, 640, 360); commit(); printf("a second time after %.1f ms\n", now() - t); breathe(300); look(); printf("and there: %06lx %06lx\n", pix(140, 200), pix(20, 20)); }
  return 0;
}
