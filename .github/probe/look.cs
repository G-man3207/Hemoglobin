// What the screen shows of our window, and what GDI knows of it.
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class Look {
  [StructLayout(LayoutKind.Sequential)] struct R { public int l, t, r, b; } [StructLayout(LayoutKind.Sequential)] struct P { public int x, y; }
  [StructLayout(LayoutKind.Sequential)] struct Head { public int size, w, h; public short planes, bits; public int a, b, c, d, e, f; }
  [DllImport("user32")] static extern IntPtr GetDC(IntPtr w); [DllImport("user32")] static extern int ReleaseDC(IntPtr w, IntPtr d); [DllImport("user32")] static extern bool GetClientRect(IntPtr w, out R r); [DllImport("user32")] static extern bool ClientToScreen(IntPtr w, ref P p);
  [DllImport("gdi32")] static extern IntPtr CreateCompatibleDC(IntPtr d); [DllImport("gdi32")] static extern bool DeleteDC(IntPtr d); [DllImport("gdi32")] static extern IntPtr SelectObject(IntPtr d, IntPtr o); [DllImport("gdi32")] static extern bool DeleteObject(IntPtr o);
  [DllImport("gdi32")] static extern IntPtr CreateDIBSection(IntPtr d, ref Head h, int how, out IntPtr bits, IntPtr s, int at); [DllImport("gdi32")] static extern bool BitBlt(IntPtr to, int x, int y, int w, int h, IntPtr from, int a, int b, uint how); [DllImport("gdi32")] static extern bool GdiFlush();
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
  public static IntPtr[] All() { var l = new List<IntPtr>(); EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == "Hemoglobin") l.Add(w); return true; }, IntPtr.Zero); return l.ToArray(); }
  // A part of what is inside the window: from the screen, or as GDI has it.
  static int[] Grab(IntPtr w, bool gdi, int x, int y, int a, int b) {
    var h = new Head { size = 40, w = a, h = -b, planes = 1, bits = 32 }; IntPtr from = GetDC(gdi ? w : IntPtr.Zero), to = CreateCompatibleDC(from), bits, map = CreateDIBSection(to, ref h, 0, out bits, IntPtr.Zero, 0), old = SelectObject(to, map);
    var p = new P(); if (!gdi) ClientToScreen(w, ref p); BitBlt(to, 0, 0, a, b, from, p.x + x, p.y + y, 0xCC0020); GdiFlush(); var all = new int[a * b]; Marshal.Copy(bits, all, 0, a * b); SelectObject(to, old); DeleteObject(map); DeleteDC(to); ReleaseDC(gdi ? w : IntPtr.Zero, from); return all; }
  static string Hex(int c) { return (c & 0xFFFFFF).ToString("x6"); }
  // The row of the green line in this column, or -1.
  static int Line(int[] c, int n) { int at = -1; for (int j = 0; j < n; j++) if ((c[j] & 0xFFFFFF) == 0x00FF00) { at = j; if (j + 1 < n && (c[j + 1] & 0xFFFFFF) != 0x00FF00) break; } return at; }
  static readonly int[] Want = { 0xFFFFFF, 0xFFFF00, 0x00FFFF, 0x00FF00, 0xFF00FF, 0xFF0000, 0x0000FF, 0 };
  // The eight colours of the film, whose left edge, width and first row are known, and what GDI has there.
  public static string Colours(IntPtr w, int left, int wide, int row) {
    SetThreadDpiAwarenessContext((IntPtr)(-4)); var s = new StringBuilder(); int worst = 0; for (int i = 0; i < 8; i++) { int x = left + wide * (2 * i + 1) / 16, c = Grab(w, false, x, row, 1, 1)[0], g = Grab(w, true, x, row, 1, 1)[0]; for (int k = 0; k < 24; k += 8) worst = Math.Max(worst, Math.Abs((c >> k & 255) - (Want[i] >> k & 255))); s.Append(Hex(c) + "/" + Hex(g) + " "); }
    return s + "(screen/GDI), " + worst + " from what is right at the most"; }
  public static int Green(IntPtr w, int x) { SetThreadDpiAwarenessContext((IntPtr)(-4)); R r; GetClientRect(w, out r); int at = Line(Grab(w, false, x, 90, 1, r.b - 90), r.b - 90); return at >= 0 ? at + 90 : -1; }
  static volatile bool stops; static Thread at_work; static string said;
  // Looks all the time whether the film begins right below the green line and ends `high` rows further down.
  public static void Watch(IntPtr w, int x, int high) { stops = false; at_work = new Thread(() => { SetThreadDpiAwarenessContext((IntPtr)(-4)); int looks = 0, whole = 0, apart = 0; var places = new HashSet<int>(); var s = new StringBuilder(); R r; GetClientRect(w, out r); int n = r.b - 90;
    while (!stops) { var c = Grab(w, false, x, 90, 1, n); looks++; int g = Line(c, n); if (g < 0 || g + 3 >= n) { Thread.Sleep(3); continue; } whole++; places.Add(g); int next = c[g + 1] & 0xFFFFFF, end = g + high < n ? c[g + high] & 0xFFFFFF : -1, after = g + high + 1 < n ? c[g + high + 1] & 0xFFFFFF : -1; bool red = next == 0xFF0000 || next == 0xFF0100 || next == 0xFE0000; bool ends = after == -1 || after == 0xE0E0E0; if (!red || !ends) { if (apart++ < 6) s.Append("; line at " + (g + 90) + ", then " + Hex(next) + ", at its end " + (end < 0 ? "-" : Hex(end)) + ", then " + (after < 0 ? "-" : Hex(after))); } Thread.Sleep(2); }
    said = looks + " looks, the line in " + whole + " of them at " + places.Count + " places, film and page apart in " + apart + s; }); at_work.Start(); }
  public static string Stop() { stops = true; at_work.Join(); return said; }
  // How many different pictures a part of the window shows in that time.
  public static string Moves(IntPtr w, int x, int y, int a, int b, int ms) { SetThreadDpiAwarenessContext((IntPtr)(-4)); var clock = System.Diagnostics.Stopwatch.StartNew(); int n = 0, looks = 0; long last = 0, since = 0, longest = 0; while (clock.ElapsedMilliseconds < ms) { long h = 17; foreach (var c in Grab(w, false, x, y, a, b)) h = h * 31 + c; looks++; if (h != last) { last = h; n++; longest = Math.Max(longest, clock.ElapsedMilliseconds - since); since = clock.ElapsedMilliseconds; } Thread.Sleep(5); } return n + " pictures in " + looks + " looks over " + ms + " ms, the longest one for " + longest + " ms"; }
}
