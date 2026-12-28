# What it costs to show a film, by process, ours (next/) and Chrome without a chip for films (the machines have none), in a window and on the whole screen of 1920x1080: mac5's filmcost.sh for Windows.
$env:ONLY = 'ours'
mkdir out, .github\probe\films -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  [DllImport("kernel32")] static extern bool GetSystemTimes(out long idle, out long kernel, out long user);
  /// Milliseconds in which any of the processors had something to do, for whomever.
  public static double Busy() { long i, k, u; GetSystemTimes(out i, out k, out u); return (k + u - i) / 10000.0; }
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); [DllImport("kernel32")] static extern bool QueryProcessCycleTime(IntPtr p, out ulong c); [DllImport("kernel32")] static extern bool QueryThreadCycleTime(IntPtr t, out ulong c); [DllImport("kernel32")] static extern IntPtr GetCurrentThread();
  /// Milliseconds of the processor that a process took, by its cycles. Its times are no good: Windows looks with each tick of its clock who is at work, and never sees whoever begins right after one and is done before the next.
  static double each; public static double Took(int id) {
    if (each == 0) { ulong a, b; var w = System.Diagnostics.Stopwatch.StartNew(); System.Threading.Thread.CurrentThread.Priority = System.Threading.ThreadPriority.Highest; QueryThreadCycleTime(GetCurrentThread(), out a); w.Restart(); while (w.ElapsedMilliseconds < 300) { } QueryThreadCycleTime(GetCurrentThread(), out b); each = (b - a) / w.Elapsed.TotalMilliseconds; System.Threading.Thread.CurrentThread.Priority = System.Threading.ThreadPriority.Normal; }
    var h = OpenProcess(0x1000, false, id); if (h == IntPtr.Zero) return 0; ulong c; var ok = QueryProcessCycleTime(h, out c); CloseHandle(h); return ok ? c / each : 0; }
  public static double PerMs() { Took(0); return each; }
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
}
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$films = '.github\probe\films'; $from = 'https://test-videos.co.uk/vids/bigbuckbunny'; $name = 'Big_Buck_Bunny_1080_10s_5MB'
foreach ($x in @('h264.mp4', "mp4/h264/1080/$name.mp4"), @('vp9.webm', "webm/vp9/1080/$name.webm"), @('av1.mp4', "mp4/av1/1080/$name.mp4")) { curl.exe -sfL -m 120 -o "$films\$($x[0])" "$from/$($x[1])"; "$($x[0]) $((Get-Item "$films\$($x[0])" -ErrorAction SilentlyContinue).Length)" }
$log = "$PWD\out\seen.txt"; '' | Set-Content $log -Encoding ascii
$server = Start-Process python ".github\probe\films.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 3
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
"--- ours $(if ($zip) { .\hemo.exe --version }), Chrome $((Get-Item $chrome).VersionInfo.ProductVersion), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS, the screen: $([Glass]::Set(1920, 1080)) $([System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Width)"; Start-Sleep 3
# Milliseconds of the processor so far, by what a process is for.
function costs($program) {
  $all = @{}; foreach ($x in Get-CimInstance Win32_Process -Filter "Name='$program' OR Name='dwm.exe' OR Name='csrss.exe'") {
    $role = if ($x.Name -ne $program) { $x.Name -replace '\.exe' } elseif ($x.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } elseif ($x.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }
    $all[$role] += [W]::Took($x.ProcessId); $all["$role by its times"] += ($x.UserModeTime + $x.KernelModeTime) / 10000 }; $all
}
function seen($who) {
  $l = @(Get-Content $log | Where-Object { $_ -match " $who&" } | Select-Object -Last 11 | ForEach-Object { , ($_ -split '[ &]') }); if ($l.Count -lt 2) { return "no word of it: $(Get-Content $log | Select-Object -Last 2)" }
  $a, $b = $l[0], $l[-1]; "$([Math]::Round(([int]$b[2] - [int]$a[2]) / ([double]$b[0] - [double]$a[0]), 1)) pictures a second, $([int]$b[3] - [int]$a[3]) lost by its own count, in $($b[4]); IT SAYS THAT $([Math]::Round(([int]$b[5] - [int]$a[5]) / ([double]$b[0] - [double]$a[0]), 1)) a second WENT TO THE SCREEN AND $([int]$b[6] - [int]$a[6]) WERE LEFT OUT"
}
# Whether it moves on the screen: twenty looks at its middle in two seconds, and how many of them were new.
function moves {
  $all = @(); foreach ($i in 1..20) { $b = New-Object System.Drawing.Bitmap 160, 90; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(560, 400, 0, 0, $b.Size); $g.Dispose()
    $m = New-Object IO.MemoryStream; $b.Save($m, [System.Drawing.Imaging.ImageFormat]::Bmp); $b.Dispose(); $all += [BitConverter]::ToString([System.Security.Cryptography.MD5]::Create().ComputeHash($m.ToArray())); Start-Sleep -Milliseconds 100 }
  "    on the screen: $(@($all | Select-Object -Unique).Count) different pictures in 20 looks"
}
function take($what, $who, $program) {
  $a = costs $program; $t = Get-Date; $x = [W]::Busy(); Start-Sleep 12; $all = [int](([W]::Busy() - $x) / ((Get-Date) - $t).TotalSeconds); $b = costs $program; $s = ((Get-Date) - $t).TotalSeconds
  $each = $b.Keys | ForEach-Object { [pscustomobject]@{ role = $_; ms = [int](($b[$_] - $a[$_]) / $s) } } | Where-Object ms -ge 5 | Sort-Object ms -Descending; $old = $each | Where-Object role -match 'by its times'; $each = $each | Where-Object role -notmatch 'by its times'
  "  $what`: $(($each | Measure-Object ms -Sum).Sum) ms a second by cycles, $(($old | Measure-Object ms -Sum).Sum) by times, the whole computer $all ($(($each | ForEach-Object { "$($_.role) $($_.ms)" }) -join ', ')); $(seen $who)"
}
"$([int][W]::PerMs()) cycles are a millisecond"; $x = [W]::Busy(); Start-Sleep 12; "with nothing open: $([int](([W]::Busy() - $x) / 12)) ms a second"
# ONLY=ours: four times the one with 60 pictures a second, without Chrome.
$all = if ($env:ONLY -eq 'ours') { @('h264.mp4') * 4 } else { 'h264.mp4', 'vp9.webm', 'av1.mp4' }
foreach ($film in $all) { foreach ($who in $(if ($env:ONLY -eq 'ours') { @('ours') } else { 'ours', 'chrome' })) {
  $url = "http://127.0.0.1:8767/cost.html?f=$film&rate=$(if ($film -eq 'h264.mp4') { 60 } else { 30 })&who=$who$film"; $dir = "$env:TEMP\films-$(Get-Random)"; "--- $film, $who"
  if ($who -eq 'ours') { if (-not $zip) { continue }; $program = 'hemo.exe'; $kind = 'Hemoglobin'; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = $dir; mkdir $dir | Out-Null; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was }
  else { $program = 'chrome.exe'; $kind = 'Chrome_WidgetWin_1'; Start-Process $chrome "--user-data-dir=$dir", '--no-first-run', '--no-default-browser-check', '--disable-search-engine-choice-screen', $url }
  Start-Sleep 6; $w = [W]::Find($kind); [W]::MoveWindow($w, 60, 60, 1300, 800, $true) | Out-Null; [W]::SetForegroundWindow($w) | Out-Null; Start-Sleep 6
  take 'in a window' "$who$film" $program; moves; [Hands]::Shot("$PWD\out\$who-$film.png")
  hands key f11 wait 5000; take 'the whole screen' "$who$film" $program; moves; [Hands]::Shot("$PWD\out\$who-$film-full.png")
  Get-Process ($program -replace '\.exe') -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
} }
Stop-Process $server -Force; Remove-Item $films -Recurse -Force; exit 0
