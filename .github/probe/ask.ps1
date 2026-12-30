# Where boxes lie, how wide text is and how high lines are (tools/lengths.html, tools/fitted_fonts.html, sys.html), in Edge and ours, in windows on a screen of 2560x1440 at 100, 125 and 150 %: what the pages say goes into out/said.txt, lengths-cmp.py compares it. ONLY=ours|edge
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class S {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Device { public int size; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string text; public int flags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string id; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string key; }
  [StructLayout(LayoutKind.Sequential)] public struct Rect { public int left, top, right, bottom; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Info { public int size; public Rect all, free; public int flags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; }
  delegate bool Each(IntPtr m, IntPtr dc, ref Rect r, IntPtr with);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevicesW(string device, int i, ref Device d, int flags); [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string device, ref Mode m, IntPtr w, int how, IntPtr p); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string device, IntPtr m, IntPtr w, int how, IntPtr p);
  [DllImport("user32")] static extern bool EnumDisplayMonitors(IntPtr dc, IntPtr clip, Each f, IntPtr with); [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool GetMonitorInfoW(IntPtr m, ref Info i); [DllImport("shcore")] static extern int GetDpiForMonitor(IntPtr m, int kind, out uint x, out uint y);
  [DllImport("user32")] static extern int GetDisplayConfigBufferSizes(uint flags, out uint p, out uint m); [DllImport("user32")] static extern int QueryDisplayConfig(uint flags, ref uint p, byte[] paths, ref uint m, byte[] modes, IntPtr zero); [DllImport("user32")] static extern int DisplayConfigGetDeviceInfo(byte[] x); [DllImport("user32")] static extern int DisplayConfigSetDeviceInfo(byte[] x);
  [DllImport("user32")] static extern bool GetCursorPos(out Point p); [StructLayout(LayoutKind.Sequential)] struct Point { public int x, y; } public static int[] Hand() { Point p; GetCursorPos(out p); return new[] { p.x, p.y }; }
  [DllImport("user32")] public static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr m); public static void Nudge() { mouse_event(1, 1, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(30); mouse_event(1, -1, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(30); }
  delegate bool EachWindow(IntPtr w, IntPtr with); [DllImport("user32")] static extern bool EnumWindows(EachWindow f, IntPtr with); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int what, out Rect r, int size); [DllImport("user32")] static extern uint GetDpiForWindow(IntPtr w);
  /// Every window of ours, and dialogs of Windows.
  public static string Kind = "Hemoglobin"; [DllImport("user32")] static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] static extern IntPtr GetForegroundWindow(); public static void Move(int x, int y, int a, int b) { MoveWindow(GetForegroundWindow(), x, y, a, b, true); System.Threading.Thread.Sleep(600); }
  public static string Windows() { var o = new List<string>(); EnumWindows((w, x) => { StringBuilder k = new StringBuilder(100), t = new StringBuilder(400); GetClassNameW(w, k, 100); if (IsWindowVisible(w) && (k.ToString() == Kind || k.ToString() == "#32770")) { Rect r; DwmGetWindowAttribute(w, 9, out r, 16); GetWindowTextW(w, t, 400); o.Add(string.Format("{0} at {1},{2} {3}x{4} dpi {5}: {6}", k, r.left, r.top, r.right - r.left, r.bottom - r.top, GetDpiForWindow(w), t)); } return true; }, IntPtr.Zero); return string.Join("\n      ", o); }
  public static string Devices() { var o = new List<string>(); var d = new Device { size = Marshal.SizeOf(typeof(Device)) }; for (int i = 0; EnumDisplayDevicesW(null, i, ref d, 0); i++) o.Add(d.name + " " + d.text + ((d.flags & 1) != 0 ? " on" : "") + ((d.flags & 4) != 0 ? " first" : "")); return string.Join("; ", o); }
  public static string Second() { var d = new Device { size = Marshal.SizeOf(typeof(Device)) }; for (int i = 0; EnumDisplayDevicesW(null, i, ref d, 0); i++) if (d.text.Contains("USB") || d.text.Contains("Virtual") || d.text.Contains("Amyuni")) return d.name; return null; }
  public static string First() { var d = new Device { size = Marshal.SizeOf(typeof(Device)) }; for (int i = 0; EnumDisplayDevicesW(null, i, ref d, 0); i++) if ((d.flags & 4) != 0) return d.name; return null; }
  public static int Put(string device, int x, int y, int width, int height) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; EnumDisplaySettingsW(device, -1, ref m); if (width > 0) { m.width = width; m.height = height; m.bits = 32; } m.x = x; m.y = y; m.fields = 0x20 | 0x80000 | 0x100000 | 0x40000; return ChangeDisplaySettingsExW(device, ref m, IntPtr.Zero, 0x10000001, IntPtr.Zero) * 100 + ChangeDisplaySettingsExW(null, IntPtr.Zero, IntPtr.Zero, 0, IntPtr.Zero); }
  public static string Screens() { var o = new List<string>(); EnumDisplayMonitors(IntPtr.Zero, IntPtr.Zero, (IntPtr m, IntPtr dc, ref Rect r, IntPtr with) => { var i = new Info { size = Marshal.SizeOf(typeof(Info)) }; GetMonitorInfoW(m, ref i); uint a, b; GetDpiForMonitor(m, 0, out a, out b); o.Add(string.Format("{0} {1},{2} {3}x{4} free {5},{6} {7}x{8} at {9} %{10}", i.name, i.all.left, i.all.top, i.all.right - i.all.left, i.all.bottom - i.all.top, i.free.left, i.free.top, i.free.right - i.free.left, i.free.bottom - i.free.top, a * 100 / 96, (i.flags & 1) != 0 ? " first" : "")); return true; }, IntPtr.Zero); return string.Join("; ", o); }
  static void Say(byte[] to, int at, int v) { BitConverter.GetBytes(v).CopyTo(to, at); }
  static readonly int[] STEPS = { 100, 125, 150, 175, 200, 225, 250, 300, 350, 400, 450, 500 };
  public static string Scale(string device, int percent) {
    uint p, m; GetDisplayConfigBufferSizes(2, out p, out m); byte[] paths = new byte[72 * p], modes = new byte[64 * m]; QueryDisplayConfig(2, ref p, paths, ref m, modes, IntPtr.Zero);
    for (int i = 0; i < p; i++) { var h = new byte[84]; Say(h, 0, 1); Say(h, 4, 84); Array.Copy(paths, 72 * i, h, 8, 12); DisplayConfigGetDeviceInfo(h); if (Encoding.Unicode.GetString(h, 20, 64).TrimEnd('\0') != device) continue;
      var q = new byte[32]; Say(q, 0, -3); Say(q, 4, 32); Array.Copy(paths, 72 * i, q, 8, 12); int a = DisplayConfigGetDeviceInfo(q), least = BitConverter.ToInt32(q, 20), most = BitConverter.ToInt32(q, 28);
      var s = new byte[24]; Say(s, 0, -4); Say(s, 4, 24); Array.Copy(paths, 72 * i, s, 8, 12); Say(s, 20, Array.IndexOf(STEPS, percent) + least); return string.Format("asked {0}, from {1} to {2}, set {3}", a, least, most, DisplayConfigSetDeviceInfo(s)); }
    return "no such screen";
  }
}
"@
[Hands]::Sharp(); [Hands]::WholeWindows(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -match '^###' }); $all | Select-Object -Skip $from | ForEach-Object { "      $_" }; $script:from = $all.Count }
function state($what) { Start-Sleep -Milliseconds 900; "  ${what}:"; "      $([S]::Windows())" }
Invoke-WebRequest https://www.amyuni.com/downloads/usbmmidd_v2.zip -OutFile usb.zip -UseBasicParsing; Expand-Archive usb.zip usb -Force
$at = (Get-ChildItem usb -Recurse -Filter deviceinstaller64.exe | Select-Object -First 1).DirectoryName; "driver: $((Get-AuthenticodeSignature "$at\x64\usbmmIdd.dll" -ErrorAction SilentlyContinue).SignerCertificate.Subject)"
function driver { $p = Start-Process "$at\deviceinstaller64.exe" ($args -join ' ') -WorkingDirectory $at -PassThru -WindowStyle Hidden -RedirectStandardOutput "$PWD\driver.txt"; if (-not $p.WaitForExit(60000)) { '  it hangs'; shot driver; $p.Kill() }; "  $($args -join ' '): $(Get-Content "$PWD\driver.txt" | Where-Object { $_ })" }
driver install usbmmidd.inf usbmmidd; driver enableidd 1; Start-Sleep 5
"devices: $([S]::Devices())"; $two = [S]::Second(); $one = [S]::First(); "first $one, second $two"
if (-not $two) { 'no second screen'; Stop-Process $server -Force; exit 1 }

Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Smooth { [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, uint a, out uint b, uint how); public static string Is() { uint on, kind, strong, order; SystemParametersInfoW(0x4A, 0, out on, 0); SystemParametersInfoW(0x200A, 0, out kind, 0); SystemParametersInfoW(0x200C, 0, out strong, 0); SystemParametersInfoW(0x2012, 0, out order, 0); return "smooth " + on + ", kind " + kind + " (2 is ClearType), contrast " + strong + ", order " + order; } }
"@
[Smooth]::Is()
"put: $([S]::Put($two, 1024, 0, 2560, 1440))"; Start-Sleep 3; "scale: $([S]::Scale($two, 100))"; Start-Sleep 3; "now: $([S]::Screens())"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
function picture($file) { $b = New-Object System.Drawing.Bitmap 2560, 1400; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(1024, 0, 0, 0, $b.Size); $b.Save("$PWD\out\$file.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $b.Dispose() }
Add-Type -Name F -Namespace W -MemberDefinition '[DllImport("user32", CharSet = CharSet.Unicode)] public static extern System.IntPtr FindWindowW(string k, string t); [DllImport("user32")] public static extern bool MoveWindow(System.IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] public static extern bool SetForegroundWindow(System.IntPtr w);'
foreach ($k in 100, 125, 150) {
  "scale: $([S]::Scale($two, $k))"; Start-Sleep 3; "now: $([S]::Screens())"
  foreach ($b in @(@('edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'), @('ours', "$PWD\hemo.exe")) | Where-Object { -not $env:ONLY -or $_[0] -eq $env:ONLY }) {
    $u = "http://127.0.0.1:8765/all.html?$($b[0])-$k"; [S]::SetCursorPos(1030, 1435) | Out-Null
    # The window has to be on that screen before the page is laid out: it opens empty and gets its address then.
    if ($b[0] -eq 'ours') { Start-Process $b[1] 'about:blank'; Start-Sleep 7; $w = [W.F]::FindWindowW('Hemoglobin', [NullString]::Value); "  moved: $([W.F]::MoveWindow($w, 1034, 0, 2400, 1380, $true)), $w"; $null = [W.F]::SetForegroundWindow($w); Start-Sleep 2; Start-Process $b[1] $u; Start-Sleep 12; "  $([S]::Windows())" }
    else { Start-Process $b[1] "--user-data-dir=$env:TEMP\px-$($b[0])-$k --no-first-run --no-default-browser-check --disable-features=msEdgeWelcomePage --window-position=1034,0 --window-size=$([int](2400 * 100 / $k)),$([int](1380 * 100 / $k)) `"$u`""; Start-Sleep 15 }
    picture "$($b[0])-$k"; "$($b[0]) $k"
    Get-Process chrome, msedge, hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
  }
}
said
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
