using System; using System.Runtime.InteropServices; using System.Threading;
// A panel of another program at an edge of the first screen, as task bars are, and the task bar that hides by itself.
public static class Bar {
  [StructLayout(LayoutKind.Sequential)] struct R { public int l, t, r, b; }
  [StructLayout(LayoutKind.Sequential)] struct Data { public int size; public IntPtr w; public uint message, edge; public R at; public IntPtr more; }
  [StructLayout(LayoutKind.Sequential)] struct Msg { public IntPtr w; public uint what; public IntPtr a, b; public uint time; public int x, y; }
  [DllImport("shell32")] static extern IntPtr SHAppBarMessage(uint what, ref Data d);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string kind, string name);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr CreateWindowExW(uint more, string kind, string name, uint how, int x, int y, int a, int b, IntPtr of, IntPtr menu, IntPtr program, IntPtr with);
  [DllImport("user32")] static extern bool DestroyWindow(IntPtr w);
  [DllImport("user32")] static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  [DllImport("user32")] static extern int GetMessageW(out Msg m, IntPtr w, uint from, uint to);
  [DllImport("user32")] static extern IntPtr DispatchMessageW(ref Msg m);
  [DllImport("user32")] static extern bool PostThreadMessageW(uint id, uint what, IntPtr a, IntPtr b);
  [DllImport("user32")] static extern int GetSystemMetrics(int which);
  [DllImport("kernel32")] static extern uint GetCurrentThreadId();
  static Thread thread; static uint id;
  public static void Dock(int edge, int size) { Gone(); var there = new ManualResetEvent(false); thread = new Thread(() => { id = GetCurrentThreadId(); int wide = GetSystemMetrics(0), high = GetSystemMetrics(1);
      var w = CreateWindowExW(0x88, "Static", "a panel", 0x90000000, 0, 0, 10, 10, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero, IntPtr.Zero); var d = new Data { size = Marshal.SizeOf(typeof(Data)), w = w, message = 0x8123, edge = (uint)edge }; SHAppBarMessage(0, ref d);
      d.at = new R { l = 0, t = 0, r = wide, b = high }; SHAppBarMessage(2, ref d); if (edge == 0) d.at.r = d.at.l + size; else if (edge == 1) d.at.b = d.at.t + size; else if (edge == 2) d.at.l = d.at.r - size; else d.at.t = d.at.b - size; SHAppBarMessage(3, ref d);
      MoveWindow(w, d.at.l, d.at.t, d.at.r - d.at.l, d.at.b - d.at.t, true); there.Set(); Msg m; while (GetMessageW(out m, IntPtr.Zero, 0, 0) > 0) { DispatchMessageW(ref m); } SHAppBarMessage(1, ref d); DestroyWindow(w); }); thread.IsBackground = true; thread.Start(); there.WaitOne(5000); }
  public static void Gone() { if (thread == null) return; PostThreadMessageW(id, 0x12, IntPtr.Zero, IntPtr.Zero); thread.Join(3000); thread = null; }
  public static void Hides(bool on) { var d = new Data { size = Marshal.SizeOf(typeof(Data)), w = FindWindowW("Shell_TrayWnd", null), more = (IntPtr)(on ? 1 : 2) }; SHAppBarMessage(10, ref d); }
}
