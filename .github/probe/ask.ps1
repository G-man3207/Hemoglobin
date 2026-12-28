# What one step of scrolling costs the process of the windows, by ways: moving all rows in our picture, copying it to the window, scrolling in the window itself, and only the new rows. One round with each beat of the screen, as while somebody scrolls. Milliseconds of the clock: the middle and the slowest tenth.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Linq; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
public static class Copies {
  [DllImport("user32")] static extern IntPtr GetDC(IntPtr w); [DllImport("user32")] static extern int ReleaseDC(IntPtr w, IntPtr d); [DllImport("gdi32")] static extern IntPtr CreateCompatibleDC(IntPtr d); [DllImport("gdi32")] static extern IntPtr SelectObject(IntPtr d, IntPtr o);
  [DllImport("gdi32")] static extern IntPtr CreateDIBSection(IntPtr d, int[] info, uint use, out IntPtr bits, IntPtr s, uint at); [DllImport("gdi32")] static extern bool BitBlt(IntPtr d, int x, int y, int w, int h, IntPtr s, int sx, int sy, uint how); [DllImport("gdi32")] static extern bool GdiFlush();
  [DllImport("gdi32")] static extern int SetDIBitsToDevice(IntPtr d, int x, int y, int w, int h, int sx, int sy, int first, int rows, IntPtr bits, int[] info, uint use);
  [DllImport("kernel32", EntryPoint = "RtlMoveMemory")] static extern void Move(IntPtr to, IntPtr from, IntPtr size); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("user32")] static extern bool SetProcessDPIAware();
  [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern IntPtr CreateFileMappingW(IntPtr f, IntPtr a, int how, int hi, int lo, string name); [DllImport("kernel32")] static extern IntPtr MapViewOfFile(IntPtr m, int how, int hi, int lo, IntPtr size);
  static int[] Info(int w, int h) { return new[] { 40, w, -h, 1 | 32 << 16, 0, 0, 0, 0, 0, 0 }; }
  static string Say(List<double> t) { t.Sort(); return string.Format("{0:0.00} ({1:0.00})", t[t.Count / 2], t[t.Count * 9 / 10]); }
  public static string Try(int W, int H, int step, bool paced) {
    var f = new Form { FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Left = 0, Top = 0, Width = W, Height = H, TopMost = true }; f.Show(); Application.DoEvents(); var w = f.Handle;
    IntPtr bits, other; var dc = CreateCompatibleDC(IntPtr.Zero); SelectObject(dc, CreateDIBSection(dc, Info(W, H), 0, out bits, IntPtr.Zero, 0));
    var section = CreateFileMappingW(new IntPtr(-1), IntPtr.Zero, 4, 0, W * H * 4, null); other = MapViewOfFile(section, 0xF001F, 0, 0, IntPtr.Zero); IntPtr same; var strips = CreateCompatibleDC(IntPtr.Zero); SelectObject(strips, CreateDIBSection(strips, Info(W, H), 0, out same, section, 0));
    var row = new int[W]; for (int y = 0; y < H; y++) { for (int x = 0; x < W; x++) row[x] = unchecked((int)0xff000000) | (x * y & 255) << 16 | (x + y & 255) << 8 | (y & 255); Marshal.Copy(row, 0, bits + y * W * 4, W); Marshal.Copy(row, 0, other + y * W * 4, W); }
    string[] names = { "all rows up in our picture, one by one", "the same in one piece", "new rows into our picture", "our picture to the window", "the window scrolled by itself (BitBlt)", "new rows to the window (BitBlt of a shared section)", "new rows to the window (SetDIBitsToDevice)", "our picture to another one" };
    var t = names.Select(n => new List<double>()).ToArray(); double freq = Stopwatch.Frequency / 1000.0; var info = Info(W, H); var pitch = W * 4; int at = 0;
    for (int k = 0; k < 150; k++) {
      if (paced) Thread.Sleep(14);
      for (int i = 0; i < names.Length; i++) {
        at = (at + step) % (H - step); long a = Stopwatch.GetTimestamp();
        if (i == 0) for (int y = 0; y < H - step; y++) Move(bits + y * pitch, bits + (y + step) * pitch, new IntPtr(pitch));
        if (i == 1) Move(bits, bits + step * pitch, new IntPtr((long)(H - step) * pitch));
        if (i == 2) for (int y = 0; y < step; y++) Move(bits + (H - step + y) * pitch, other + (at + y) * pitch, new IntPtr(pitch));
        if (i == 7) Move(other, bits, new IntPtr((long)H * pitch));
        if (i > 2 && i < 7) { var to = GetDC(w); if (i == 3) BitBlt(to, 0, 0, W, H, dc, 0, 0, 0xCC0020); if (i == 4) BitBlt(to, 0, 0, W, H - step, to, 0, step, 0xCC0020); if (i == 5) BitBlt(to, 0, H - step, W, step, strips, 0, at, 0xCC0020); if (i == 6) SetDIBitsToDevice(to, 0, H - step, W, step, 0, H - at - step, 0, H, other, info, 0); ReleaseDC(w, to); GdiFlush(); }
        t[i].Add((Stopwatch.GetTimestamp() - a) / freq);
      }
      Application.DoEvents();
    }
    f.Close(); return string.Join("\n", names.Select((n, i) => "    " + Say(t[i]) + "  " + n));
  }
  public static void Begin() { SetProcessDPIAware(); timeBeginPeriod(1); Thread.CurrentThread.Priority = ThreadPriority.AboveNormal; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
'@
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name), the screen: $([Copies]::Set(1920, 1080))"; Start-Sleep 2; [Copies]::Begin()
foreach ($size in @(1280, 700), @(1920, 1040), @(2560, 1400), @(3840, 2120)) { foreach ($paced in $true, $false) { "=== $($size[0])x$($size[1]), 40 rows a step, $(if ($paced) { 'one round a beat' } else { 'one after the other' })"; [Copies]::Try($size[0], $size[1], 40, $paced) } }
exit 0
