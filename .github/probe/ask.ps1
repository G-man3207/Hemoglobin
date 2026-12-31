# Two screens of different scales: a window that goes from one to the other, fills one, comes back there after a new start, and what becomes of it when that screen goes.
$env:ONLY = 'ours'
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
function hands { $k = @($args | ForEach-Object { $_ }); try { [Hands]::Do($k) } catch { Add-Type 'using System; using System.Runtime.InteropServices; public static class Term { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }' -ErrorAction SilentlyContinue; [Term]::Hide(); Start-Sleep 1; [Hands]::Do($k) } }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -match '^###' }); $all | Select-Object -Skip $from | ForEach-Object { "      $_" }; $script:from = $all.Count }
function state($what) { Start-Sleep -Milliseconds 900; "  ${what}:"; "      $([S]::Windows())" }
"before: $([S]::Screens())"
Invoke-WebRequest https://www.amyuni.com/downloads/usbmmidd_v2.zip -OutFile usb.zip -UseBasicParsing; Expand-Archive usb.zip usb -Force
$at = (Get-ChildItem usb -Recurse -Filter deviceinstaller64.exe | Select-Object -First 1).DirectoryName; "driver: $((Get-AuthenticodeSignature "$at\x64\usbmmIdd.dll" -ErrorAction SilentlyContinue).SignerCertificate.Subject)"
function driver { $p = Start-Process "$at\deviceinstaller64.exe" ($args -join ' ') -WorkingDirectory $at -PassThru -WindowStyle Hidden -RedirectStandardOutput "$PWD\driver.txt"; if (-not $p.WaitForExit(60000)) { '  it hangs'; shot driver; $p.Kill() }; "  $($args -join ' '): $(Get-Content "$PWD\driver.txt" | Where-Object { $_ })" }
driver install usbmmidd.inf usbmmidd; driver enableidd 1; Start-Sleep 5
"devices: $([S]::Devices())"; $two = [S]::Second(); $one = [S]::First(); "first $one, second $two"
if (-not $two) { 'no second screen'; Stop-Process $server -Force; exit 1 }
"put: $([S]::Put($two, 1024, 0, 1920, 1080))"; Start-Sleep 3; "scale: $([S]::Scale($two, 150))"; Start-Sleep 3; "now: $([S]::Screens())"
$page = 'http://127.0.0.1:8765/screens.html?ours'
if (-not $env:ONLY) {
    '=== Chrome'; [S]::Kind = 'Chrome_WidgetWin_1'
    $chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; $a = "--user-data-dir=$env:TEMP\screens --no-first-run --no-default-browser-check http://127.0.0.1:8765/screens.html?chrome"
    Start-Process $chrome "--window-position=40,20 --window-size=975,654 $a"; Start-Sleep 6; hands click 400 400 wait 400; state 'opens'
    hands key win+shift+right wait 900; state 'Win+Shift+Right'; hands key win+shift+left wait 900; state 'and back'; hands key win+shift+right wait 900; state 'there again'
    hands key ctrl+n wait 2000; state 'Ctrl+N'; hands key alt+f4 wait 900; hands key ctrl+shift+n wait 2500; state 'a private window'; hands key alt+f4 wait 900
    hands key alt+f4 wait 2500; Start-Process $chrome $a; Start-Sleep 5; state 'started again'; hands key ctrl+n wait 2000; state 'Ctrl+N then'; hands key alt+f4 wait 900; Get-Process chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; [S]::Kind = 'Hemoglobin'
}
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
'=== opens'; Start-Process .\hemo.exe $page; Start-Sleep 5; hands by 1 1; state 'on the first screen'; shot opens
hands click 50 98 wait 300; said
'=== Win+Shift+Right and back'; hands key win+shift+right wait 800; state 'on the second'; shot second; hands click 640 640 wait 300; said; hands key win+shift+left wait 800; state 'back'; hands key win+shift+right wait 800 key win+shift+left wait 800; state 'there and back once more'
# The page's button b: its place in the page and on the screen have to be the same thing on both.
'=== dragged by its title, step by step'; [S]::Move(43, 19, 989, 661)
$r = [Hands]::Place(); $x0 = $r.X + 560; $y0 = $r.Y + 16; [S]::SetCursorPos($x0, $y0) | Out-Null; [S]::Nudge(); hands down 560 16
foreach ($x in 700, 850, 950, 1010, 1040, 1100, 1200, 1400, 1700, 1400, 1100, 1040, 1010, 950, 800, 700, 1500) { $h = [S]::Hand(); foreach ($i in 1..8) { [S]::SetCursorPos($h[0] + ($x - $h[0]) * $i / 8, 200) | Out-Null; Start-Sleep -Milliseconds 25 }; Start-Sleep -Milliseconds 350; $r = [Hands]::Place(); "  hand at ${x}: window $($r.X),$($r.Y) $($r.Width)x$($r.Height), the hand is $([Math]::Round(100 * ($x - $r.X) / $r.Width)) % across and $(200 - $r.Y) down"; if ($x -in 1010, 1100) { shot "drag-$x" } }
hands up 0 0; state 'let go on the second'; shot let-go
$r = [Hands]::Place(); hands click ([int](1.5 * 440)) ([int](1.5 * 218) + 132) wait 300; said
'=== larger and smaller there'; hands key win+up wait 900; state 'maximized'; shot max; hands key f11 wait 1200; state 'F11'; shot full; hands key f11 wait 900 key win+down wait 900; state 'as before'
'=== what opens from there'; hands key ctrl+n wait 1500; state 'Ctrl+N'; shot new; hands key ctrl+w wait 900
hands click 190 134 wait 1800; state 'window.open'; shot small; said; hands key ctrl+w wait 900
hands key ctrl+shift+n wait 3000; state 'a private window'; shot private; hands key alt+f4 wait 900
hands key alt+f wait 700; shot menu; hands key escape wait 300 key ctrl+o wait 2500; state 'Ctrl+O'; shot chooser; hands key escape wait 700
'=== it ends there and starts again'; [S]::Move(1200, 60, 1500, 900); state 'wholly there'; hands key alt+f4 wait 2500; Start-Process .\hemo.exe $page; Start-Sleep 4; state 'started'; [S]::Move(640, 40, 1484, 990); state 'across both'; hands key alt+f4 wait 2500; state 'ended'; Start-Process .\hemo.exe $page; Start-Sleep 4; state 'started'; shot again
'=== the scale changes under it'; "$([S]::Scale($two, 100))"; Start-Sleep 2; state 'the second at 100 %'; "$([S]::Scale($two, 200))"; Start-Sleep 2; state 'at 200 %'; shot at-200; "$([S]::Scale($two, 150))"; Start-Sleep 2
'=== the second at the left, the first at 125 %'; "$([S]::Put($two, -1920, -200, 0, 0))"; Start-Sleep 3; "$([S]::Scale($one, 125))"; Start-Sleep 2; "now: $([S]::Screens())"; state 'where it is'; shot left
$r = [Hands]::Place(); hands click ([int](1.5 * 440)) ([int](1.5 * 218) + 132) wait 300; said; hands key win+shift+right wait 900; state 'on the first'; hands click 550 383 wait 300; said; shot first-125; hands key win+shift+left wait 900; state 'on the second again'
'=== that screen goes'; driver enableidd 0; Start-Sleep 4; "now: $([S]::Screens())"; state 'where it is'; shot gone; hands click 300 300 wait 300; said
hands key alt+f4 wait 2500; Start-Process .\hemo.exe $page; Start-Sleep 4; state 'started without it'; shot without
Stop-Process $server -Force; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
