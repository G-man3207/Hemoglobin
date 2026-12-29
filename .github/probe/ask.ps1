# Windows 11 on ARM (ON=windows-11-arm), whose emulator runs our program for Intel: do pages open, how quick is it beside Edge, which is made for that processor, what do films cost, what does it take. For each candidate. ONLY=released: does the website's line install what people get. ONLY=aarch64: the program for ARM itself, of a run of win-arm-pack.sh.
$env:ONLY = 'released'
mkdir out, .github\probe\films -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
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
# Windows 11 asks its first user about privacy there, over all windows.
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function title { (Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Where-Object MainWindowTitle | Select-Object -First 1).MainWindowTitle }
function front { [W]::SetForegroundWindow([W]::Find('Hemoglobin')) | Out-Null; Start-Sleep -Milliseconds 300 }
function mid($all) { $s = @($all | Sort-Object); $s[[int][Math]::Floor($s.Count / 2)] }
function stopped { Get-Process hemo, Hemoglobin, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; foreach ($i in 1..60) { if (-not (Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue)) { break }; Start-Sleep -Milliseconds 50 } }
$os = Get-CimInstance Win32_OperatingSystem; $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
"$($os.Caption) $($os.Version).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR), $($os.OSArchitecture), $($cpu.Name) x $env:NUMBER_OF_PROCESSORS, this shell $env:PROCESSOR_ARCHITECTURE, $([int]($os.TotalVisibleMemorySize / 1MB)) GB"
if ($env:ONLY -eq 'released') { '--- the line of the website'; $t = Get-Date; try { irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex } catch { "it says: $_" }; "  after $([int]((Get-Date) - $t).TotalSeconds) s"; exit 0 }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $seen = "$PWD\out\seen.txt"; '' | Set-Content $seen -Encoding ascii
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; $films = Start-Process python ".github\probe\films.py `"$seen`"" -PassThru -WindowStyle Hidden; Start-Sleep 3
$zip = Get-ChildItem next -Recurse -Filter "hemoglobin-windows-$(if ($env:ONLY -match 'aarch64') { 'aarch64' } else { 'x86_64' }).zip" | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; $hemo = "$PWD\hemo.exe"
# As install.ps1 does it.
$program = [IO.File]::ReadAllBytes($hemo); $program[[BitConverter]::ToInt32($program, 60) + 92] = 2; $exe = "$PWD\Hemoglobin.exe"; [IO.File]::WriteAllBytes($exe, $program)
'--- without a window'; foreach ($i in 1..3) { $t = Get-Date; $said = & $hemo --version 2>&1; "  $said after $([int]((Get-Date) - $t).TotalMilliseconds) ms, status $LASTEXITCODE" }
"  what install.ps1 asks: $(& $hemo --once open 'data:text/html,hello' | Select-String hello -Quiet)"
foreach ($url in 'data:text/html,<h1>hello</h1>', 'https://example.com/', 'https://en.wikipedia.org/wiki/Stockholm', 'https://github.com/', 'https://www.bbc.com/news') { $t = Get-Date; $said = (& $hemo --once open $url 2>&1 | Out-String) -split "`n" | Select-Object -First 3; "  $url after $([int]((Get-Date) - $t).TotalMilliseconds) ms: $((($said -join ' | ') -replace '\s+', ' ') | ForEach-Object { $_.Substring(0, [Math]::Min(160, $_.Length)) })" }
'--- a window'
foreach ($i in 1..3) { $t = Get-Date; Start-Process $exe 'https://en.wikipedia.org/wiki/Stockholm'; foreach ($k in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }; "  its window after $([int]((Get-Date) - $t).TotalMilliseconds) ms"
  foreach ($k in 1..300) { if ((title) -match 'Wikipedia') { break }; Start-Sleep -Milliseconds 50 }; "  its title after $([int]((Get-Date) - $t).TotalMilliseconds) ms: $(title)"; Start-Sleep 4; shot "wikipedia-$i"; if ($i -lt 3) { stopped; Start-Sleep 1 } }
front; hands move 400 400 wait 100; foreach ($k in 1..10) { hands wheel 0 -120 wait 200 }; shot scrolled
"  $((Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(hemo|Hemoglobin)\.exe' } | ForEach-Object { "$(if ($_.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }) $([int]($_.PrivatePageCount / 1MB)) MB, $([int](($_.KernelModeTime + $_.UserModeTime) / 10000)) ms" }) -join '; ')"
stopped; Start-Process $exe 'http://127.0.0.1:8765/speed.html?who=ours'; Start-Sleep 25; shot speed; stopped
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"; $no = '--no-first-run', '--no-default-browser-check'
Start-Process $edge (@("--user-data-dir=$env:TEMP\arm-edge", 'http://127.0.0.1:8765/speed.html?who=edge') + $no); Start-Sleep 15; Get-Content $log | Where-Object { $_ -match '^###.*numbers' } | ForEach-Object { "  $_" }; stopped
'--- starts, until a page has run a script'
foreach ($who in 'ours', 'edge') { $all = foreach ($i in 1..8) { $c = (Get-Content $seen | Measure-Object).Count; $t = Get-Date; $url = "http://127.0.0.1:8767/start.html?$who"
    if ($who -eq 'ours') { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\arm-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process $exe $url; $env:LOCALAPPDATA = $was } else { Start-Process $edge (@("--user-data-dir=$env:TEMP\arm-edge", $url) + $no) }
    while ((Get-Content $seen | Measure-Object).Count -le $c -and ((Get-Date) - $t).TotalSeconds -lt 20) { Start-Sleep -Milliseconds 10 }; [int]((Get-Date) - $t).TotalMilliseconds; Start-Sleep -Milliseconds 300; stopped }; "  $who`: median $(mid $all) ms ($(($all | Sort-Object) -join ' '))" }
'--- films, on the whole screen'; "the screen: $([Glass]::Set(1920, 1080))"; $name = 'Big_Buck_Bunny_1080_10s_5MB'; $from = 'https://test-videos.co.uk/vids/bigbuckbunny'; $dir = '.github\probe\films'
foreach ($x in @('h264.mp4', "mp4/h264/1080/$name.mp4"), @('vp9.webm', "webm/vp9/1080/$name.webm"), @('av1.mp4', "mp4/av1/1080/$name.mp4")) { curl.exe -sfL -m 120 -o "$dir\$($x[0])" "$from/$($x[1])" }
function costs { $all = @{}; foreach ($x in Get-CimInstance Win32_Process -Filter "Name='hemo.exe' OR Name='Hemoglobin.exe' OR Name='msedge.exe'") { $role = if ($x.Name -eq 'msedge.exe') { if ($x.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } else { 'browser' } } elseif ($x.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; $all[$role] += [W]::Took($x.ProcessId) }; $all }
foreach ($film in 'h264.mp4', 'vp9.webm', 'av1.mp4') { foreach ($who in 'ours', 'edge') { $url = "http://127.0.0.1:8767/cost.html?f=$film&rate=$(if ($film -eq 'h264.mp4') { 60 } else { 30 })&who=$who$film"
  if ($who -eq 'ours') { Start-Process $exe $url } else { Start-Process $edge (@("--user-data-dir=$env:TEMP\arm-edge", $url) + $no) }; Start-Sleep 6; if ($who -eq 'ours') { front }; hands key f11 wait 5000
  $a = costs; $t = Get-Date; Start-Sleep 10; $b = costs; $s = ((Get-Date) - $t).TotalSeconds; $each = $b.Keys | ForEach-Object { [pscustomobject]@{ role = $_; ms = [int](($b[$_] - $a[$_]) / $s) } } | Sort-Object ms -Descending
  $l = @(Get-Content $seen | Where-Object { $_ -match " $who$film&" } | Select-Object -Last 9 | ForEach-Object { , ($_ -split '[ &]') }); $rate = if ($l.Count -gt 1) { "$([Math]::Round(([int]$l[-1][5] - [int]$l[0][5]) / ([double]$l[-1][0] - [double]$l[0][0]), 1)) a second went to the screen, $([int]$l[-1][6] - [int]$l[0][6]) left out" } else { "no word of it: $((Get-Content $seen | Select-Object -Last 1))" }
  "  $film, $who`: $(($each | Measure-Object ms -Sum).Sum) ms a second ($(($each | ForEach-Object { "$($_.role) $($_.ms)" }) -join ', ')); $rate"; shot "film-$who-$film"; stopped; Start-Sleep 1 } }
'--- Speedometer, 3 rounds'; $url = 'https://browserbench.org/Speedometer3.1/?iterationCount=3&startAutomatically'
foreach ($i in 1..2) { $said = & $hemo --session "arm$i" --once open $url then wait 'script=benchmarkClient._hasResults' 400000 then eval 'document.getElementById(`"result-number`").textContent' 2>&1 | Select-Object -Last 3; "  ours: $("$said" -replace '\s+', ' ')" }
Start-Process $edge (@('--user-data-dir=' + "$env:TEMP\arm-edge2", '--remote-debugging-port=9333', $url) + $no); Start-Sleep 5; "  edge: $(node .github\probe\ask.mjs 'globalThis.benchmarkClient?._hasResults ? document.getElementById(\"result-number\").textContent : null' 300) | $(node .github\probe\ask.mjs 'document.title + location.hash + document.querySelector(\"#info-label, h1\")?.textContent' 5)"; stopped
$seenevents = Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'Application Error' } -MaxEvents 5 -ErrorAction SilentlyContinue | Where-Object { $_.Message -match 'hemo' } | ForEach-Object { ($_.Message -split "`n" | Select-Object -First 5) -join ' | ' }; "--- what ended by itself: $(if ($seenevents) { $seenevents } else { 'nothing' })"
Stop-Process $server, $films -Force; Remove-Item $dir -Recurse -Force; exit 0
