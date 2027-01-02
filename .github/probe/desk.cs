using System; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading;
[ComImport, Guid("a5cd92ff-29be-454c-8d04-d82879fb3f1b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDesks { [PreserveSig] int IsHere(IntPtr w, out int here); [PreserveSig] int Which(IntPtr w, out Guid id); [PreserveSig] int Move(IntPtr w, ref Guid id); }
// Windows of our own on the virtual desktops, by the three functions that Windows has for everybody.
public static class E {
  [StructLayout(LayoutKind.Sequential)] struct Msg { public IntPtr w; public uint what; public IntPtr a, b; public uint time; public int x, y; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr CreateWindowExW(uint more, string kind, string name, uint how, int x, int y, int a, int b, IntPtr of, IntPtr menu, IntPtr program, IntPtr with);
  [DllImport("user32")] static extern bool DestroyWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32")] static extern bool PeekMessageW(out Msg m, IntPtr w, uint from, uint to, uint how); [DllImport("user32")] static extern IntPtr DispatchMessageW(ref Msg m);
  [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int a, out int v, int n); [DllImport("dwmapi")] static extern int DwmSetWindowAttribute(IntPtr w, int a, ref int v, int n);
  static IDesks desks = (IDesks)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("aa509086-5ca9-4c25-8f95-589d3c07b48a")));
  public static void Pump(int ms) { var c = Stopwatch.StartNew(); do { Msg m; while (PeekMessageW(out m, IntPtr.Zero, 0, 0, 1)) DispatchMessageW(ref m); Thread.Sleep(5); } while (c.ElapsedMilliseconds < ms); }
  public static IntPtr Make(string name, int x) { return CreateWindowExW(0, "Static", name, 0xCF0000, x, 100, 400, 300, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero); }
  public static void Show(IntPtr w, int how) { ShowWindow(w, how); } public static void Gone(IntPtr w) { DestroyWindow(w); } public static bool Front(IntPtr w) { return SetForegroundWindow(w); }
  [DllImport("user32")] static extern bool IsZoomed(IntPtr w); [DllImport("user32")] static extern IntPtr GetWindowLongPtrW(IntPtr w, int i); [DllImport("user32")] static extern IntPtr SetWindowLongPtrW(IntPtr w, int i, IntPtr v); [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int a, int b, uint how); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w);
  [StructLayout(LayoutKind.Sequential)] public struct R { public int l, t, r, b; } [DllImport("user32")] static extern bool GetWindowRect(IntPtr w, out R r);
  /// Shows a window that is on its way to another desktop, in one of these ways.
  public static string Way(IntPtr w, string how) { const int STYLE = -16, MORE = -20; switch (how) {
      case "1 usual": ShowWindow(w, 1); break; case "4 without the keyboard": ShowWindow(w, 4); break; case "3 large": ShowWindow(w, 3); break;
      case "3 large, and never active meanwhile": { var m = GetWindowLongPtrW(w, MORE); SetWindowLongPtrW(w, MORE, (IntPtr)((long)m | 0x08000000)); ShowWindow(w, 3); SetWindowLongPtrW(w, MORE, m); break; }
      case "4, then 3, and never active meanwhile": { var m = GetWindowLongPtrW(w, MORE); SetWindowLongPtrW(w, MORE, (IntPtr)((long)m | 0x08000000)); ShowWindow(w, 4); ShowWindow(w, 3); SetWindowLongPtrW(w, MORE, m); break; }
      case "its style says large, and 8": SetWindowLongPtrW(w, STYLE, (IntPtr)((long)GetWindowLongPtrW(w, STYLE) | 0x01000000)); ShowWindow(w, 8); break;
      case "large by its style and its place, and 8": SetWindowLongPtrW(w, STYLE, (IntPtr)((long)GetWindowLongPtrW(w, STYLE) | 0x01000000)); SetWindowPos(w, IntPtr.Zero, -8, -8, 1040, 740, 0x34); ShowWindow(w, 8); break; }
    R r; GetWindowRect(w, out r); return string.Format("{0}, {1}{2},{3} {4}x{5}", IsWindowVisible(w) ? "visible" : "NOT visible", IsZoomed(w) ? "large, " : "", r.l, r.t, r.r - r.l, r.b - r.t); }
  [StructLayout(LayoutKind.Sequential)] struct Place { public int size, flags, shows, minX, minY, maxX, maxY; public R usual; } [DllImport("user32")] static extern bool GetWindowPlacement(IntPtr w, ref Place p); [DllImport("user32")] static extern bool SetWindowPlacement(IntPtr w, ref Place p);
  public static string Placement(IntPtr w) { var p = new Place { size = 44 }; GetWindowPlacement(w, ref p); R r; GetWindowRect(w, out r); return string.Format("is at {0},{1} {2}x{3}{4}, and its usual place is {5},{6} {7}x{8}, shows {9}", r.l, r.t, r.r - r.l, r.b - r.t, IsZoomed(w) ? " large" : "", p.usual.l, p.usual.t, p.usual.r - p.usual.l, p.usual.b - p.usual.t, p.shows); }
  /// Has Windows write down where it is as its usual place, while nobody sees it. `hides`: with SW_HIDE, or else without a change of that.
  public static void Keep(IntPtr w) { var p = new Place { size = 44 }; GetWindowPlacement(w, ref p); p.shows = 0; SetWindowPlacement(w, ref p); }
  // The usual place once it is large.
  public static string Later(IntPtr w, int x, int y, int a, int b) { var p = new Place { size = 44 }; GetWindowPlacement(w, ref p); p.usual.l = x; p.usual.t = y; p.usual.r = x + a; p.usual.b = y + b; p.shows = 8; return SetWindowPlacement(w, ref p) ? "set" : "refused"; }
  public static string Large(IntPtr w) { return IsZoomed(w) ? "large" : "not large"; }
  static string Ms(Stopwatch c) { return (c.Elapsed.TotalMilliseconds).ToString("0.00") + " ms"; }
  public static Guid Which(IntPtr w) { Guid id; desks.Which(w, out id); return id; }
  public static string Ask(IntPtr w) { Guid id; int here; var c = Stopwatch.StartNew(); int a = desks.Which(w, out id); var t = Ms(c); int b = desks.IsHere(w, out here); int cloaked; DwmGetWindowAttribute(w, 14, out cloaked, 4); return string.Format("which {0:x8} {1} in {2}; here {3:x8} {4}; cloaked {5}{6}", a, id, t, b, here, cloaked, GetForegroundWindow() == w ? "; IN FRONT" : ""); }
  public static string To(IntPtr w, Guid id) { var c = Stopwatch.StartNew(); int r = desks.Move(w, ref id); return string.Format("move {0:x8} in {1}", r, Ms(c)); }
  public static string Cloak(IntPtr w, bool on) { int v = on ? 1 : 0; return string.Format("cloak {0} {1:x8}", on, DwmSetWindowAttribute(w, 13, ref v, 4)); }
  public static string Cost(IntPtr w, int n) { Guid id; int here; var c = Stopwatch.StartNew(); for (int i = 0; i < n; i++) desks.Which(w, out id); var a = c.Elapsed.TotalMilliseconds / n; c.Restart(); for (int i = 0; i < n; i++) desks.IsHere(w, out here); return string.Format("which {0:0.000} ms, here {1:0.000} ms each", a, c.Elapsed.TotalMilliseconds / n); }
  // How long until it can be seen here, or -1.
  public static int Comes(IntPtr w, int most) { var c = Stopwatch.StartNew(); while (c.ElapsedMilliseconds < most) { int v; DwmGetWindowAttribute(w, 14, out v, 4); if (v == 0) return (int)c.ElapsedMilliseconds; Pump(1); } return -1; }
}
