# Two fingers on a precision touchpad that only pretends (CreateSyntheticPointerDevice2, Windows 11 of 2026), 125 times a second: what a plain window hears of them, and how even the steps of a page are
# in Edge, Chrome and ours (old/ and next/), by the page's own word.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms;
public static class Pad {
  [StructLayout(LayoutKind.Sequential)] struct Params { public int kind; public uint most; public int shows; public IntPtr screen; public uint width, height; public int options; }
  [DllImport("user32", SetLastError = true)] static extern IntPtr CreateSyntheticPointerDevice2(ref Params p); [DllImport("user32", SetLastError = true)] static extern bool InjectSyntheticPointerInput(IntPtr device, byte[] all, uint count); [DllImport("kernel32")] static extern IntPtr GetModuleHandleW([MarshalAs(UnmanagedType.LPWStr)] string n); [DllImport("kernel32")] static extern IntPtr GetProcAddress(IntPtr m, string n);
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, uint a, IntPtr b, uint how); [DllImport("user32")] static extern bool EnableMouseInPointer(bool b);
  public static bool Animate() { return SystemParametersInfoW(0x1043, 0, (IntPtr)1, 3); }
  static IntPtr device; const int WIDE = 12000, HIGH = 8000;
  public static string Has() {
    var m = GetModuleHandleW("user32.dll"); var s = ""; foreach (var n in new[] { "CreateSyntheticPointerDevice2", "InjectTouchpadAction", "RegisterTouchpadCapableWindow", "GetPointerTouchpadInfo", "ReportWindowContentInertia" }) s += n + (GetProcAddress(m, n) == IntPtr.Zero ? " no, " : " yes, ");
    if (GetProcAddress(m, "CreateSyntheticPointerDevice2") == IntPtr.Zero) return s + "so no touchpad can be made";
    var p = new Params { kind = 5, most = 5, shows = 3, width = WIDE, height = HIGH, options = 1 }; device = CreateSyntheticPointerDevice2(ref p); if (device == IntPtr.Zero) { s += "with shows 3: " + Marshal.GetLastWin32Error() + ", "; p.shows = 2; device = CreateSyntheticPointerDevice2(ref p); } return s + (device == IntPtr.Zero ? "NOT MADE: " + Marshal.GetLastWin32Error() : "made"); }
  public static bool Made { get { return device != IntPtr.Zero; } }
  static string wrong = "";
  static void Tell(int flags, int[] x, int y) { var all = new byte[152 * x.Length]; for (int i = 0; i < x.Length; i++) { int o = 152 * i; Action<int, int> put = (at, v) => BitConverter.GetBytes(v).CopyTo(all, o + at); put(0, 5); put(8, 5); put(12, i); put(20, flags); put(48, x[i]); put(52, y); } if (!InjectSyntheticPointerInput(device, all, (uint)x.Length) && wrong == "") wrong = "refused " + flags.ToString("x") + ": " + Marshal.GetLastWin32Error(); }
  /// Two fingers go `far` (in 1/100 mm, up is below 0) in `ms`, one place each `pause` ms, slower towards the end if `rests`.
  public static string Go(int far, int ms, double pause, bool rests) { wrong = ""; timeBeginPeriod(1); Thread.CurrentThread.Priority = ThreadPriority.Highest; SetCursorPos(400, 400); Thread.Sleep(100); var x = new[] { 4800, 6900 }; int from = far < 0 ? HIGH - 900 : 900; var w = Stopwatch.StartNew(); Tell(0x10006, x, from); double t = pause; while (t < ms) { while (w.Elapsed.TotalMilliseconds < t) { if (t - w.Elapsed.TotalMilliseconds > 2) Thread.Sleep(1); } double k = t / ms; if (rests) k = 1 - (1 - k) * (1 - k); Tell(0x20006, x, from + (int)(far * k)); t += pause; } Tell(0x40000, x, from + far); Thread.CurrentThread.Priority = ThreadPriority.Normal; return wrong == "" ? "" : " (" + wrong + ")"; }
  class Plain : Form { public List<string> all = new List<string>(); Stopwatch w = Stopwatch.StartNew(); protected override void WndProc(ref Message m) { if (m.Msg == 0x20A || m.Msg == 0x20E || m.Msg >= 0x240 && m.Msg <= 0x260) all.Add(w.Elapsed.TotalMilliseconds.ToString("0.0") + " " + m.Msg.ToString("x") + (m.Msg == 0x20A || m.Msg == 0x20E ? " " + (short)((long)m.WParam >> 16) : "")); base.WndProc(ref m); } }
  /// What a window without any idea of touchpads hears.
  public static string Hears(int far, int ms, bool rests) { var f = new Plain { Left = 50, Top = 50, Width = 800, Height = 600, StartPosition = FormStartPosition.Manual, TopMost = true }; f.Show(); f.Activate(); var said = ""; var t = new Thread(() => { Thread.Sleep(500); said = Go(far, ms, 8, rests); Thread.Sleep(1500); f.BeginInvoke((Action)f.Close); }); t.Start(); Application.Run(f); t.Join(); return f.all.Count + " messages" + said + ": " + string.Join("; ", f.all.GetRange(0, Math.Min(70, f.all.Count))); }
}
'@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR); animations on: $([Pad]::Animate())"; [Pad]::Has()
if (-not [Pad]::Made) { exit 0 }
"a plain window, evenly: $([Pad]::Hears(-5000, 900, $false))"
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in @('one', 'old'), @('two', 'next')) { $zip = Get-ChildItem $x[1] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[0] hemo.exe; "$($x[0]) ($($x[1])/): $(& ".\$($x[0])\hemo.exe" --version)" } }
$others = @{ Edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'; Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe' }
foreach ($x in 'Edge', 'Chrome', 'one', 'two') {
  $url = "http://127.0.0.1:8765/even.html?who=$x"
  if ($others[$x]) { Start-Process $others[$x] "--user-data-dir=$env:TEMP\pad-$x", '--no-first-run', '--no-default-browser-check', '--window-size=1000,700', '--window-position=10,10', $url }
  else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\pad-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $url; $env:LOCALAPPDATA = $was }
  Start-Sleep 7; if (-not $others[$x]) { [Hands]::Restore(); Start-Sleep 1 }
  foreach ($w in @('evenly, 50 mm in 0.9 s', -5000, 900, $false), @('slowly, 25 mm in 1.5 s', -2500, 1500, $false), @('a flick, 40 mm in 0.25 s', -4000, 250, $false)) { $n = @(Select-String -Path $log -Pattern "### $x ").Count; $said = [Pad]::Go($w[1], $w[2], 8, $w[3]); foreach ($i in 1..70) { Start-Sleep -Milliseconds 100; if (@(Select-String -Path $log -Pattern "### $x ").Count -gt $n) { break } }; "$x, $($w[0])$said`: $(if (@(Select-String -Path $log -Pattern "### $x ").Count -gt $n) { (Get-Content $log -Encoding utf8 | Where-Object { $_ -match "### $x " } | Select-Object -Last 1) -replace '^.*?### \S+ \d+: ' } else { 'nothing moved' })" }
  [Hands]::Shot("$PWD\out\$x.png"); Get-Process hemo, msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Stop-Process $server -Force
exit 0
