using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading;
// How long a browser of ours takes to end: until none of its windows can be seen, and until none of its processes is there.
public static class Ends {
  delegate bool Each(IntPtr w, IntPtr p);
  [DllImport("user32.dll")] static extern bool EnumWindows(Each e, IntPtr p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr w);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr w, uint m, IntPtr a, IntPtr b);
  [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] static extern void keybd_event(byte key, byte scan, uint flags, UIntPtr extra);
  [DllImport("winmm.dll")] static extern uint timeBeginPeriod(uint ms);
  static bool Ours(IntPtr w) { if (!IsWindowVisible(w)) return false; var t = new StringBuilder(60); GetClassNameW(w, t, 60); return t.ToString() == "Hemoglobin"; }
  public static List<IntPtr> Seen() { var all = new List<IntPtr>(); EnumWindows((w, p) => { if (Ours(w)) all.Add(w); return true; }, IntPtr.Zero); return all; }
  public static string Title() { var all = Seen(); if (all.Count == 0) return "no window"; var t = new StringBuilder(200); GetWindowTextW(all[0], t, 200); return t.ToString(); }
  public static int Processes() { int n = 0; foreach (var name in new[] { "Hemoglobin", "hemo" }) foreach (var p in Process.GetProcessesByName(name)) { n++; p.Dispose(); } return n; }
  public static int Comes(int most) { timeBeginPeriod(1); var c = Stopwatch.StartNew(); while (c.ElapsedMilliseconds < most) { if (Seen().Count > 0) return (int)c.ElapsedMilliseconds; Thread.Sleep(2); } return -1; }
  static volatile int went, came, turn;
  /// From now on: when the windows go that are there, and when another one comes. `Watched` says it.
  public static void Watch(int most) { var first = new HashSet<IntPtr>(Seen()); int mine = ++turn; went = came = -1; timeBeginPeriod(1); var c = Stopwatch.StartNew();
    var t = new Thread(() => { while (turn == mine && c.ElapsedMilliseconds < most && (went < 0 || came < 0)) { var now = Seen(); if (turn != mine) return; if (went < 0 && !now.Exists(w => first.Contains(w))) went = (int)c.ElapsedMilliseconds; if (came < 0 && now.Exists(w => !first.Contains(w))) came = (int)c.ElapsedMilliseconds; Thread.Sleep(3); } }); t.IsBackground = true; t.Start(); }
  public static string Watched() { return "the old window stood for " + went + " ms, the new one was there after " + came + " ms"; }
  static void Key(byte k, bool up) { keybd_event(k, 0, up ? 2u : 0u, UIntPtr.Zero); }
  /// `how`: the button that closes the last window, or Ctrl+Shift+Q. Answers both in milliseconds, -1 for never.
  public static int[] End(string how, int most) { timeBeginPeriod(1); var all = Seen(); if (all.Count == 0) return new[] { -2, -2 }; if (how == "keys" && !Ours(GetForegroundWindow())) return new[] { -3, -3 };
    int gone = -1, none = -1; var c = Stopwatch.StartNew();
    if (how == "keys") { Key(0x11, false); Key(0x10, false); Key(0x51, false); Key(0x51, true); Key(0x10, true); Key(0x11, true); } else foreach (var w in all) PostMessageW(w, 0x10, IntPtr.Zero, IntPtr.Zero);
    while (c.ElapsedMilliseconds < most) { if (gone < 0 && Seen().Count == 0) gone = (int)c.ElapsedMilliseconds; if (gone >= 0 && Processes() == 0) { none = (int)c.ElapsedMilliseconds; break; } Thread.Sleep(3); } return new[] { gone, none }; }
}
