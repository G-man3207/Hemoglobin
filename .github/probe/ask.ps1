# When Windows' compositor reads a window that is drawn with BitBlt, as ours: a window gets a new plain colour so many milliseconds after each beat of the screen, in one BitBlt, and the screen is photographed.
# A picture with two colours was read while it was written.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
public static class Phase {
  [DllImport("user32")] static extern IntPtr GetDC(IntPtr w); [DllImport("user32")] static extern int ReleaseDC(IntPtr w, IntPtr d); [DllImport("gdi32")] static extern IntPtr CreateCompatibleDC(IntPtr d); [DllImport("gdi32")] static extern bool DeleteDC(IntPtr d); [DllImport("gdi32")] static extern IntPtr SelectObject(IntPtr d, IntPtr o);
  [DllImport("gdi32")] static extern IntPtr CreateDIBSection(IntPtr d, int[] info, uint use, out IntPtr bits, IntPtr s, uint at); [DllImport("gdi32")] static extern bool BitBlt(IntPtr d, int x, int y, int w, int h, IntPtr s, int sx, int sy, uint how); [DllImport("gdi32")] static extern bool GdiFlush();
  [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("dwmapi")] static extern int DwmGetCompositionTimingInfo(IntPtr w, byte[] about); [DllImport("dwmapi")] static extern int DwmFlush(); [DllImport("user32")] static extern bool SetProcessDPIAware();
  static long[] Row() { var b = new byte[296]; BitConverter.GetBytes(292).CopyTo(b, 0); DwmGetCompositionTimingInfo(IntPtr.Zero, b); return new[] { BitConverter.ToInt64(b, 28), BitConverter.ToInt64(b, 12) }; }
  static volatile bool ends; static volatile int torn, looks, news; static double copy, copies; static Form f; static IntPtr h; static int W, H; static volatile bool by_flush; static double phase;
  static void Draw() {
    timeBeginPeriod(1); Thread.CurrentThread.Priority = ThreadPriority.Highest; IntPtr bits; var dc = CreateCompatibleDC(IntPtr.Zero); SelectObject(dc, CreateDIBSection(dc, new[] { 40, W, -H, 1 | 32 << 16, 0, 0, 0, 0, 0, 0 }, 0, out bits, IntPtr.Zero, 0)); var row = new int[W]; int n = 0; double freq = Stopwatch.Frequency / 1000.0; long last = 0; copy = 0; copies = 0;
    while (!ends) {
      n++; int c = 0xff << 24 | (n * 53 & 255) << 16 | (n * 97 & 255) << 8 | (n * 151 & 255); for (int i = 0; i < W; i++) row[i] = c; for (int y = 0; y < H; y++) Marshal.Copy(row, 0, bits + y * W * 4, W);
      if (by_flush) DwmFlush(); else { var r = Row(); long now = Stopwatch.GetTimestamp(), due = r[0] + (long)(phase * freq); while (due <= now || due <= last + r[1] / 2) due += r[1]; last = due; while (true) { double left = (due - Stopwatch.GetTimestamp()) / freq; if (left <= 0) break; if (left > 2.5) Thread.Sleep(1); } }
      long a = Stopwatch.GetTimestamp(); var to = GetDC(h); BitBlt(to, 0, 0, W, H, dc, 0, 0, 0xCC0020); ReleaseDC(h, to); GdiFlush(); copy += (Stopwatch.GetTimestamp() - a) / freq; copies++;
    }
    DeleteDC(dc);
  }
  static void Look(object where) {
    var p = (int[])where; IntPtr bits; var screen = GetDC(IntPtr.Zero); var dc = CreateCompatibleDC(screen); SelectObject(dc, CreateDIBSection(dc, new[] { 40, 2, -H, 1 | 32 << 16, 0, 0, 0, 0, 0, 0 }, 0, out bits, IntPtr.Zero, 0)); var now = new int[2 * H]; int was = 0;
    while (!ends) { BitBlt(dc, 0, 0, 2, H, screen, p[0], p[1], 0xCC0020); GdiFlush(); Marshal.Copy(bits, now, 0, 2 * H); looks++; bool two = false; for (int y = 1; y < H && !two; y++) two = now[2 * y] != now[0]; if (two) torn++; if (now[0] != was) news++; was = now[0]; }
    DeleteDC(dc); ReleaseDC(IntPtr.Zero, screen);
  }
  /// `ms` after each beat, or right after DwmFlush below 0.
  public static string Try(double ms, int seconds) { torn = looks = news = 0; ends = false; by_flush = ms < 0; phase = ms; var a = new Thread(Draw); var b = new Thread(Look) { Priority = ThreadPriority.AboveNormal }; a.Start(); Thread.Sleep(300); var at = f.PointToScreen(new System.Drawing.Point(W / 3, 0)); b.Start(new[] { at.X, at.Y }); var w = Stopwatch.StartNew(); while (w.ElapsedMilliseconds < seconds * 1000) { Application.DoEvents(); Thread.Sleep(5); } ends = true; a.Join(); b.Join(); return string.Format("{0}: {1} torn of {2} new pictures ({3} looks), one copy {4:0.0} ms, {5:0} a second", ms < 0 ? "after DwmFlush" : ms.ToString("0.0") + " ms after the beat", torn, news, looks, copy / copies, copies / (seconds + 0.3)); }
  public static string Open(int w, int h2) { SetProcessDPIAware(); W = w; H = h2; f = new Form { FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Left = 10, Top = 10, Width = w, Height = h2, TopMost = true }; f.Show(); Application.DoEvents(); h = f.Handle; var r = Row(); return w + "x" + h2 + ", a beat of " + (r[1] * 1000.0 / Stopwatch.Frequency).ToString("0.00") + " ms"; }
  public static void Close() { f.Close(); Application.DoEvents(); }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
'@
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
foreach ($size in @(1024, 768, 980, 700), @(1920, 1080, 1880, 1000)) {
  "screen $($size[0])x$($size[1]): $([Phase]::Set($size[0], $size[1]))"; Start-Sleep 2; "=== a window of $([Phase]::Open($size[2], $size[3]))"
  foreach ($ms in -1, 0, 1, 2, 3, 4, 5, 6, 8, 10, 12, 14) { "  $([Phase]::Try($ms, 6))" }; [Phase]::Close()
}
exit 0
