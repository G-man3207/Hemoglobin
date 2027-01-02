using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading;
// Windows of ours: whether one can be seen, and what there is otherwise.
public static class Seek {
  delegate bool Each(IntPtr w, IntPtr p); struct R { public int l, t, r, b; }
  [DllImport("user32.dll")] static extern bool EnumWindows(Each e, IntPtr p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr w);
  [DllImport("user32.dll")] static extern bool IsHungAppWindow(IntPtr w);
  [DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr w, out int id);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr w, out R r);
  [DllImport("user32.dll")] static extern bool IsIconic(IntPtr w);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr w, uint m, IntPtr a, IntPtr b);
  [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr w, int a, out int v, int n);
  [DllImport("winmm.dll")] static extern uint timeBeginPeriod(uint ms);
  static string Kind(IntPtr w) { var t = new StringBuilder(200); GetClassNameW(w, t, 200); return t.ToString(); }
  public static IntPtr Seen() { IntPtr f = IntPtr.Zero; EnumWindows((w, p) => { if (!IsWindowVisible(w) || Kind(w) != "Hemoglobin") return true; f = w; return false; }, IntPtr.Zero); return f; }
  public static int Wait(int most) { timeBeginPeriod(1); var c = Stopwatch.StartNew(); while (c.ElapsedMilliseconds < most) { if (Seen() != IntPtr.Zero) return (int)c.ElapsedMilliseconds; Thread.Sleep(2); } return -1; }
  /// Until so many of them can be seen, or -1.
  public static int Many(int n, int most) { var c = Stopwatch.StartNew(); while (c.ElapsedMilliseconds < most) { int k = 0; EnumWindows((w, p) => { if (IsWindowVisible(w) && Kind(w) == "Hemoglobin") k++; return true; }, IntPtr.Zero); if (k >= n) return (int)c.ElapsedMilliseconds; Thread.Sleep(2); } return -1; }
  [DllImport("dbghelp.dll", SetLastError = true)] static extern bool MiniDumpWriteDump(IntPtr p, int id, IntPtr file, int kind, IntPtr a, IntPtr b, IntPtr c);
  /// Photographs of what the processes of ours do right now, the oldest first, which is the browser: FOLDER\NAME-K-ID.dmp. Answers how long that took.
  public static string Photo(string folder, string name, int most) { var c = Stopwatch.StartNew(); var all = new List<Process>(Process.GetProcessesByName("Hemoglobin")); all.Sort((x, y) => { try { return x.StartTime.CompareTo(y.StartTime); } catch { return 0; } }); int k = 0;
    foreach (var p in all) { if (k >= most) break; try { using (var f = System.IO.File.Create(string.Format("{0}\\{1}-{2}-{3}.dmp", folder, name, k++, p.Id))) MiniDumpWriteDump(p.Handle, p.Id, f.SafeFileHandle.DangerousGetHandle(), 0x1000, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero); } catch (Exception) { } } return all.Count + " processes in " + c.ElapsedMilliseconds + " ms"; }
  /// From so many ms on nobody else gets a processor for so long.
  public static void Hog(int from, int ms) { if (ms <= 0) return; Process.GetCurrentProcess().PriorityClass = ProcessPriorityClass.High; for (int k = 0; k < Environment.ProcessorCount; k++) { var t = new Thread(() => { Thread.Sleep(from); var c = Stopwatch.StartNew(); while (c.ElapsedMilliseconds < ms) { } }); t.Priority = ThreadPriority.Highest; t.IsBackground = true; t.Start(); } }
  public static void Close() { var w = Seen(); if (w != IntPtr.Zero) PostMessageW(w, 0x10, IntPtr.Zero, IntPtr.Zero); }
  static int Count() { int n = 0; foreach (var p in Process.GetProcessesByName("Hemoglobin")) { n++; p.Dispose(); } return n; }
  public static int Gone(int most) { var c = Stopwatch.StartNew(); while (c.ElapsedMilliseconds < most) { if (Count() == 0) return (int)c.ElapsedMilliseconds; Thread.Sleep(10); } return -1; }
  public static string All() { var of = new HashSet<int>(); foreach (var p in Process.GetProcessesByName("Hemoglobin")) of.Add(p.Id); var s = new StringBuilder();
    EnumWindows((w, p) => { int id; GetWindowThreadProcessId(w, out id); if (!of.Contains(id)) return true; R r; GetWindowRect(w, out r); int cloaked; DwmGetWindowAttribute(w, 14, out cloaked, 4); var t = new StringBuilder(200); GetWindowTextW(w, t, 200);
      s.AppendFormat("  window {0:x} of {1}: {2} '{3}', {4}{5}{6}cloaked {7}, {8},{9} {10}x{11}\n", (long)w, id, Kind(w), t, IsWindowVisible(w) ? "visible, " : "NOT visible, ", IsIconic(w) ? "minimised, " : "", IsHungAppWindow(w) ? "HUNG, " : "", cloaked, r.l, r.t, r.r - r.l, r.b - r.t); return true; }, IntPtr.Zero); return s.Length == 0 ? "  no window at all" : s.ToString().TrimEnd(); }
}
