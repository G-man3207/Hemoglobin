# Two builds of ours in turns on the same computer, the one in old/ and that in next/: starts, Speedometer without a window, and what films cost on the whole screen of 1920x1080, in milliseconds of the processor by cycles. ONLY=films, starts, pictures or speed: that alone.
$env:ONLY = 'starts aarch64'
mkdir out, .github\probe\films, one, two -Force | Out-Null
$kind = 'x86_64'; if ($env:ONLY -match 'aarch64') { $kind = 'aarch64'; $env:ONLY = ($env:ONLY -replace 'aarch64', '').Trim(); Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force } # ONLY='starts aarch64' with ON=windows-11-arm: the programs for ARM itself.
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
$log = "$PWD\out\seen.txt"; '' | Set-Content $log -Encoding ascii
foreach ($x in @('one', 'old'), @('two', 'next')) { $zip = Get-ChildItem $x[1] -Recurse -Filter "hemoglobin-windows-$kind.zip" | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[0] hemo.exe; "$($x[0]) ($($x[1])/): $(& ".\$($x[0])\hemo.exe" --version), $([int]((Get-Item ".\$($x[0])\hemo.exe").Length / 1000)) kB" }
$name = 'Big_Buck_Bunny_1080_10s_5MB'; $films = '.github\probe\films'; $from = 'https://test-videos.co.uk/vids/bigbuckbunny'
$server = Start-Process python ".github\probe\films.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 3
"$((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS, the screen: $([Glass]::Set(1920, 1080)); $([int][W]::PerMs()) cycles are a millisecond"
function mid($all) { $s = @($all | Sort-Object); $s[[int][Math]::Floor($s.Count / 2)] }
function stopped { Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; foreach ($i in 1..60) { if (-not (Get-Process hemo -ErrorAction SilentlyContinue)) { break }; Start-Sleep -Milliseconds 50 } }
function begun($exe, $url) { $dir = "$env:TEMP\pair-$(Get-Random)"; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = $dir; mkdir $dir | Out-Null; Start-Process ".\$exe\hemo.exe" $url; $env:LOCALAPPDATA = $was }
# Milliseconds of the processor so far, by what a process is for.
function costs { $all = @{}; foreach ($x in Get-CimInstance Win32_Process -Filter "Name='hemo.exe' OR Name='dwm.exe'") { $role = if ($x.Name -ne 'hemo.exe') { 'dwm' } elseif ($x.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; $all[$role] += [W]::Took($x.ProcessId) }; $all }
if ($env:ONLY -in $null, '', 'starts') {
  $t = @{ one = @(); two = @() }
  foreach ($i in 1..16) { foreach ($x in $(if ($i % 2) { 'one', 'two' } else { 'two', 'one' })) { $n = (Get-Content $log | Measure-Object).Count; $a = Get-Date; begun $x "http://127.0.0.1:8767/start.html?$x"; while ((Get-Content $log | Measure-Object).Count -le $n -and ((Get-Date) - $a).TotalSeconds -lt 15) { Start-Sleep -Milliseconds 10 }; $t[$x] += [int]((Get-Date) - $a).TotalMilliseconds; Start-Sleep -Milliseconds 300; stopped } }
  foreach ($x in 'one', 'two') { "starts, $x`: median $(mid $t[$x]) ms until its page has run a script ($(($t[$x] | Sort-Object) -join ' '))" }
}
if ($env:ONLY -in $null, '', 'pictures') {
  foreach ($x in 'one', 'two', 'two', 'one') { $n = @(Select-String -Path $log -Pattern 'pictures-').Count; begun $x "http://127.0.0.1:8767/pictures.html?$x"; foreach ($i in 1..300) { if (@(Select-String -Path $log -Pattern 'pictures-').Count -gt $n) { break }; Start-Sleep -Milliseconds 100 }; "pictures, ms each: $((Get-Content $log | Where-Object { $_ -match 'pictures-' } | Select-Object -Last 1) -replace '^\S+ pictures-')"; stopped }
}
if ($env:ONLY -in $null, '', 'speed') {
  $url = 'https://browserbench.org/Speedometer3.1/?iterationCount=3&startAutomatically'
  $all = @{ one = @(); two = @() }
  foreach ($x in $(if ($env:ONLY -eq 'speed') { @('one', 'two', 'two', 'one') * 5 } else { 'one', 'two', 'two', 'one' })) { $said = & ".\$x\hemo.exe" --session "pair$(Get-Random)" --once open $url then wait 'script=benchmarkClient._hasResults' 400000 then eval 'document.getElementById(`"result-number`").textContent' 2>&1 | Select-Object -Last 2
    if ("$said" -match '([0-9.]+)') { $all[$x] += [double]$Matches[1] } else { "Speedometer, $x`: $said" } }
  foreach ($x in 'one', 'two') { "Speedometer, $x`: median $(mid $all[$x]), the mean $([Math]::Round(($all[$x] | Measure-Object -Average).Average, 2)) ($($all[$x] -join ' '))" }
}
if ($env:ONLY -in $null, '', 'films') {
  foreach ($x in @('h264.mp4', "mp4/h264/1080/$name.mp4"), @('vp9.webm', "webm/vp9/1080/$name.webm"), @('av1.mp4', "mp4/av1/1080/$name.mp4")) { curl.exe -sfL -m 120 -o "$films\$($x[0])" "$from/$($x[1])" }
  foreach ($film in 'h264.mp4', 'vp9.webm', 'av1.mp4') { foreach ($x in 'one', 'two', 'two', 'one') {
    begun $x "http://127.0.0.1:8767/cost.html?f=$film&rate=$(if ($film -eq 'h264.mp4') { 60 } else { 30 })&who=$x$film"; Start-Sleep 5; $w = [W]::Find('Hemoglobin'); [W]::SetForegroundWindow($w) | Out-Null; hands key f11 wait 5000
    $a = costs; $t = Get-Date; Start-Sleep 10; $b = costs; $s = ((Get-Date) - $t).TotalSeconds; $each = $b.Keys | ForEach-Object { [pscustomobject]@{ role = $_; ms = [int](($b[$_] - $a[$_]) / $s) } } | Sort-Object ms -Descending
    $l = @(Get-Content $log | Where-Object { $_ -match " $x$film&" } | Select-Object -Last 9 | ForEach-Object { , ($_ -split '[ &]') }); $rate = if ($l.Count -gt 1) { "$([Math]::Round(([int]$l[-1][5] - [int]$l[0][5]) / ([double]$l[-1][0] - [double]$l[0][0]), 1)) a second went to the screen, $([int]$l[-1][6] - [int]$l[0][6]) left out" } else { 'no word of it' }
    "$film, $x`: $(($each | Measure-Object ms -Sum).Sum) ms a second ($(($each | ForEach-Object { "$($_.role) $($_.ms)" }) -join ', ')); $rate"
    if ($film -eq 'h264.mp4') { [Hands]::Shot("$PWD\out\$x.png") }; stopped; Start-Sleep 1 } }
}
Stop-Process $server -Force; Remove-Item $films -Recurse -Force; exit 0
