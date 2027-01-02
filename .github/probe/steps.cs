using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading;
// What becomes of our windows, in the order in which Windows tells of it, and what a user does with one that is named by its title.
public static class Steps {
  delegate void Heard(IntPtr hook, uint what, IntPtr w, int of, int child, uint thread, uint time); delegate bool Each(IntPtr w, IntPtr a);
  [StructLayout(LayoutKind.Sequential)] struct Msg { public IntPtr w; public uint what; public IntPtr a, b; public uint time; public int x, y; }
  [StructLayout(LayoutKind.Sequential)] struct R { public int l, t, r, b; }
  [DllImport("user32")] static extern IntPtr SetWinEventHook(uint from, uint to, IntPtr module, Heard f, uint process, uint thread, uint how);
  [DllImport("user32")] static extern bool PeekMessageW(out Msg m, IntPtr w, uint from, uint to, uint how); [DllImport("user32")] static extern IntPtr DispatchMessageW(ref Msg m); [DllImport("kernel32")] static extern uint GetTickCount();
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder s, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder s, int n);
  [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr a); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32")] static extern bool IsZoomed(IntPtr w); [DllImport("user32")] static extern bool IsIconic(IntPtr w);
  [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint what, IntPtr a, IntPtr b); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern IntPtr GetForegroundWindow(); [DllImport("user32")] static extern void mouse_event(uint how, int x, int y, uint data, IntPtr more);
  [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int a, out int v, int n); [DllImport("dwmapi", EntryPoint = "DwmGetWindowAttribute")] static extern int PlaceOf(IntPtr w, int a, out R r, int n);
  static string Kind(IntPtr w) { var s = new StringBuilder(200); GetClassNameW(w, s, 200); return s.ToString(); } static string Title(IntPtr w) { var s = new StringBuilder(400); GetWindowTextW(w, s, 400); return s.ToString(); }
  static string Name(IntPtr w) { var t = Title(w); if (Kind(w) != "Hemoglobin") return Kind(w); int i = t.IndexOf("page "); return i < 0 ? "'" + t + "' " + ((long)w).ToString("x") : "PAGE " + t.Substring(i + 5, 1); }
  static List<KeyValuePair<uint[], IntPtr>> all = new List<KeyValuePair<uint[], IntPtr>>(); static Heard f = Take; static bool listens; static uint began;
  static void Take(IntPtr hook, uint what, IntPtr w, int of, int child, uint thread, uint time) { if (of == 0 && child == 0 && (what == 3 || Kind(w) == "Hemoglobin")) all.Add(new KeyValuePair<uint[], IntPtr>(new[] { time, what }, w)); }
  public static void Begin() { all.Clear(); began = GetTickCount(); if (listens) return; listens = true; foreach (uint k in new uint[] { 3, 0x8002, 0x8017 }) SetWinEventHook(k, k == 3 ? 3 : k + 1, IntPtr.Zero, f, 0, 0, 0); }
  public static string For(int ms) { var c = Stopwatch.StartNew(); do { Msg m; while (PeekMessageW(out m, IntPtr.Zero, 0, 0, 1)) DispatchMessageW(ref m); Thread.Sleep(5); } while (c.ElapsedMilliseconds < ms);
    var s = ""; foreach (var e in all) { uint k = e.Key[1]; s += (s == "" ? "" : " | ") + (int)(e.Key[0] - began) + " " + Name(e.Value) + (k == 3 ? " IN FRONT" : k == 0x8002 ? " shows" : k == 0x8003 ? " hides" : k == 0x8017 ? " cloaked" : " uncloaked"); } return s; }
  static IntPtr Find(string title) { var found = IntPtr.Zero; EnumWindows((w, a) => { int v; if (!IsWindowVisible(w) || Kind(w) != "Hemoglobin" || !Title(w).Contains(title) || title == "" && (DwmGetWindowAttribute(w, 14, out v, 4) != 0 || v != 0)) return true; found = w; return false; }, IntPtr.Zero); return found; }
  // To the front, as by a click on its button in the task bar. "": the topmost one on this desktop.
  public static bool Front(string title) { var w = Find(title); if (w == IntPtr.Zero) return false; mouse_event(1, 0, 0, 0, IntPtr.Zero); SetForegroundWindow(w); Thread.Sleep(400); return GetForegroundWindow() == w; }
  public static void Close(string title) { PostMessageW(Find(title), 0x10, IntPtr.Zero, IntPtr.Zero); } public static void Large(string title) { PostMessageW(Find(title), 0x112, (IntPtr)0xF030, IntPtr.Zero); } public static void Usual(string title) { PostMessageW(Find(title), 0x112, (IntPtr)0xF120, IntPtr.Zero); }
  [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int a, int b, uint how); public static bool Move(string title, int x, int y, int a, int b) { return SetWindowPos(Find(title), IntPtr.Zero, x, y, a, b, 0x14); }
  public static string Where(string title) { var w = Find(title); R r; if (w == IntPtr.Zero || PlaceOf(w, 9, out r, 16) != 0) return title + ": none"; return string.Format("{0}: {1},{2} {3}x{4}{5}{6}", title, r.l, r.t, r.r - r.l, r.b - r.t, IsZoomed(w) ? ", large" : "", IsIconic(w) ? ", put away" : ""); }
}
