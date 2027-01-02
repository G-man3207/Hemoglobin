# TWO FINGERS ON A PRECISION TOUCHPAD that only pretends, as Microsoft's guide does it (learn.microsoft.com/windows/win32/input-precisiontouchpad/precision-touchpad-guide; works on windows-11-arm, Windows 2025 says "not supported"): what a plain window hears of them, and how far, how long and how evenly the same fingers scroll and enlarge a page in Chrome, Edge and ours (next/, old/ if there).
$ErrorActionPreference = 'Continue'; mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
public static class Pad {
  [StructLayout(LayoutKind.Sequential)] struct Params { public int kind; public uint most; public int shows; public IntPtr screen; public uint width, height; public int options; }
  [DllImport("user32", SetLastError = true)] static extern IntPtr CreateSyntheticPointerDevice2(ref Params p); [DllImport("user32", SetLastError = true)] static extern bool InjectSyntheticPointerInput(IntPtr device, byte[] all, uint count);
  [DllImport("kernel32")] static extern IntPtr GetModuleHandleW([MarshalAs(UnmanagedType.LPWStr)] string n); [DllImport("kernel32")] static extern IntPtr GetProcAddress(IntPtr m, string n); [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  static IntPtr device; static uint time = 1; static string wrong = "";
  public static string Make() { if (GetProcAddress(GetModuleHandleW("user32.dll"), "CreateSyntheticPointerDevice2") == IntPtr.Zero) return "this Windows can't make one";
    var p = new Params { kind = 5, most = 5, shows = 3, width = 12000, height = 8000, options = 1 }; device = CreateSyntheticPointerDevice2(ref p); return device == IntPtr.Zero ? "NOT MADE: " + Marshal.GetLastWin32Error() : "made"; }
  public static bool Made { get { return device != IntPtr.Zero; } }
  [DllImport("user32", SetLastError = true)] static extern bool SystemParametersInfoW(uint what, uint a, int[] b, uint how);
  /// `TOUCHPAD_PARAMETERS_V1`: what Windows says of touchpads, and with `set` that two fingers scroll and enlarge, also beside a mouse.
  public static string Settings(bool set) { var a = new int[11]; a[0] = 1; if (!SystemParametersInfoW(0xAE, 44, a, 0)) return "nothing: " + Marshal.GetLastWin32Error(); if (set) { a[4] = (a[4] | 0x195) & ~0x200; if (!SystemParametersInfoW(0xAF, 44, a, 3)) return "not set: " + Marshal.GetLastWin32Error(); Thread.Sleep(500); a[0] = 1; SystemParametersInfoW(0xAE, 44, a, 0); }
    return "contacts " + a[1] + ", there " + (a[3] & 1) + ", a mouse " + (a[3] >> 2 & 1) + ", enabled " + (a[3] >> 3 & 1) + ", active " + (a[3] >> 4 & 1) + "; stays beside a mouse " + (a[4] & 1) + ", two fingers scroll " + (a[4] >> 7 & 1) + ", enlarge " + (a[4] >> 8 & 1) + ", the other way " + (a[4] >> 9 & 1) + ", sensitivity " + a[5] + ", speed " + a[6]; }
  static void Tell(int flags, double[] at) { int n = at.Length / 2; var all = new byte[152 * n]; for (int i = 0; i < n; i++) { int o = 152 * i; Action<int, int> put = (where, v) => BitConverter.GetBytes(v).CopyTo(all, o + where); put(0, 5); put(8, 5); put(12, i); put(20, flags); put(48, (int)at[2 * i]); put(52, (int)at[2 * i + 1]); put(72, (int)time); } if (!InjectSyntheticPointerInput(device, all, (uint)n) && wrong == "") wrong = " (refused " + flags.ToString("x") + ": " + Marshal.GetLastWin32Error() + ")"; }
  /// The fingers go from their places (x, y, x, y, in 1/100 mm) to others within so many ms, 125 times a second, with the mouse at `x`, `y`.
  public static string Go(int x, int y, double[] from, double[] to, int ms) { wrong = ""; timeBeginPeriod(1); Thread.CurrentThread.Priority = ThreadPriority.Highest; SetCursorPos(x, y); Thread.Sleep(150); var w = Stopwatch.StartNew(); uint began = time; Tell(0x4006, from); double t = 8; var at = new double[from.Length];
    while (t <= ms) { while (w.Elapsed.TotalMilliseconds < t) { if (t - w.Elapsed.TotalMilliseconds > 2) Thread.Sleep(1); } for (int i = 0; i < at.Length; i++) at[i] = from[i] + (to[i] - from[i]) * t / ms; time = began + (uint)t; Tell(0x4006, at); t += 8; }
    time += 8; Tell(0x4000, to); time += 1000; Thread.CurrentThread.Priority = ThreadPriority.Normal; return wrong; }
  public static void Key(byte k) { keybd_event(k, 0, 0, UIntPtr.Zero); Thread.Sleep(30); keybd_event(k, 0, 2, UIntPtr.Zero); }
  class Plain : Form { public List<string> all = new List<string>(); Stopwatch w = Stopwatch.StartNew(); protected override void WndProc(ref Message m) { if (m.Msg == 0x20A || m.Msg == 0x20E || m.Msg >= 0x240 && m.Msg <= 0x260) all.Add(w.Elapsed.TotalMilliseconds.ToString("0") + (m.Msg == 0x20A ? "" : m.Msg == 0x20E ? " side" : " " + m.Msg.ToString("x")) + " " + (short)((long)m.WParam >> 16) + (((long)m.WParam & 0xFFFF) != 0 ? " keys " + ((long)m.WParam & 0xFFFF) : "")); base.WndProc(ref m); } }
  /// What a window without any idea of touchpads hears.
  public static string Hears(double[] from, double[] to, int ms) { var f = new Plain { Left = 50, Top = 50, Width = 800, Height = 600, StartPosition = FormStartPosition.Manual, TopMost = true }; f.Show(); f.Activate(); var said = ""; var t = new Thread(() => { Thread.Sleep(500); said = Go(400, 400, from, to, ms); Thread.Sleep(2500); f.BeginInvoke((Action)f.Close); }); t.Start(); Application.Run(f); t.Join(); return f.all.Count + " messages" + said + ": " + string.Join("; ", f.all.GetRange(0, Math.Min(400, f.all.Count))); }
}
'@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuild).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR); a touchpad: $([Pad]::Make())"; if (-not [Pad]::Made) { exit 0 }
"settings: $([Pad]::Settings($false))"; "settings now: $([Pad]::Settings($true))"
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
# Each gesture: its name, where the two fingers are, where they go, and in how many milliseconds. The touchpad is 120 x 80 mm.
$all = @(@('up 50 mm in 0.9 s', (4800, 7000, 6900, 7000), (4800, 2000, 6900, 2000), 900), @('up 25 mm in 1.5 s', (4800, 6000, 6900, 6000), (4800, 3500, 6900, 3500), 1500), @('up 5 mm in 0.5 s', (4800, 6000, 6900, 6000), (4800, 5500, 6900, 5500), 500), @('a flick up, 40 mm in 0.2 s', (4800, 7000, 6900, 7000), (4800, 3000, 6900, 3000), 200), @('a flick down, 40 mm in 0.2 s', (4800, 2000, 6900, 2000), (4800, 6000, 6900, 6000), 200), @('to the left 40 mm in 0.8 s', (6000, 4000, 8100, 4000), (2000, 4000, 4100, 4000), 800),
  @('together, 40 to 20 mm in 0.6 s', (4000, 4000, 8000, 4000), (5000, 4000, 7000, 4000), 600), @('apart, 20 to 40 mm in 0.6 s', (5000, 4000, 7000, 4000), (4000, 4000, 8000, 4000), 600), @('together again, 40 to 20 mm in 0.6 s', (4000, 4000, 8000, 4000), (5000, 4000, 7000, 4000), 600), @('apart, 20 to 60 mm in 1 s', (5000, 4000, 7000, 4000), (3000, 4000, 9000, 4000), 1000), @('together, 60 to 20 mm in 1 s', (3000, 4000, 9000, 4000), (5000, 4000, 7000, 4000), 1000))
foreach ($i in 0, 3, 6, 7) { $g = $all[$i]; "a plain window, $($g[0]): $([Pad]::Hears([double[]]$g[1], [double[]]$g[2], $g[3]))" }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in @('one', 'old'), @('two', 'next')) { $zip = Get-ChildItem $x[1] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[0] hemo.exe; "$($x[0]) ($($x[1])/): $(& ".\$($x[0])\hemo.exe" --version)" } }
$others = @{ Edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe' }
foreach ($x in 'Chrome', 'Edge', 'two', 'one') {
  $url = "http://127.0.0.1:8765/pad.html?who=$x"
  if ($others[$x]) { Start-Process $others[$x] "--user-data-dir=$env:TEMP\pad-$x", '--no-first-run', '--no-default-browser-check', '--window-size=1000,700', '--window-position=10,10', $url }
  else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\pad-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $url; $env:LOCALAPPDATA = $was }
  Start-Sleep 9; if (-not $others[$x]) { [Hands]::Restore(); Start-Sleep 1 }; "=== $x"
  foreach ($g in $all) { [Pad]::Key(0x52); Start-Sleep -Milliseconds 900; $n = @(Select-String -Path $log -Pattern "### $x ").Count; $said = [Pad]::Go(400, 400, [double[]]$g[1], [double[]]$g[2], $g[3]); foreach ($i in 1..60) { Start-Sleep -Milliseconds 100; if (@(Select-String -Path $log -Pattern "### $x ").Count -gt $n) { break } }; Start-Sleep -Milliseconds 300
    "  $($g[0])$said`: $(if (@(Select-String -Path $log -Pattern "### $x ").Count -gt $n) { (Get-Content $log -Encoding utf8 | Where-Object { $_ -match "### $x " } | Select-Object -Last 1) -replace '^.*?### \S+ \d+: ' } else { 'nothing' })" }
  [Hands]::Shot("$PWD\out\$x.png"); Get-Process hemo, msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Stop-Process $server -Force; exit 0
