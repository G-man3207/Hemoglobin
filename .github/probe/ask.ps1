# Issue 44: a film as YouTube sends it (old/ has those of probe-tubefilms) makes all of Windows sluggish on an older laptop. How much of the processor does it take, by process, how many pictures get lost, and how long do OTHER programs wait meanwhile?
$env:ONLY = 'next,edge@dark/vp9-60,glow/vp9-60,glow/none,glow/vp9-30@0,2'
# On all four processors, and with one or two of them taken away. WHO (in ONLY, before @): next, 0.6.6 or any other release, next-normal (its pages have the usual rank), next-mend (only what unpacks has it), edge; then the films (glow/vp9-60: on YouTube's page as glow.html has it, dark/vp9-60: that without the glow, glow/none: without a film), and how many processors are taken away: 'next,edge@av1-60,vp9-60@0,2'.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how);
  [DllImport("kernel32")] static extern bool GetSystemTimes(out long idle, out long kernel, out long user);
  public static double Busy() { long i, k, u; GetSystemTimes(out i, out k, out u); return (k + u - i) / 10000.0; }
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); [DllImport("kernel32")] static extern bool QueryProcessCycleTime(IntPtr p, out ulong c); [DllImport("kernel32")] static extern bool QueryThreadCycleTime(IntPtr t, out ulong c); [DllImport("kernel32")] static extern IntPtr GetCurrentThread();
  static double each; public static double Took(int id) {
    if (each == 0) { ulong a, b; var w = System.Diagnostics.Stopwatch.StartNew(); System.Threading.Thread.CurrentThread.Priority = System.Threading.ThreadPriority.Highest; QueryThreadCycleTime(GetCurrentThread(), out a); w.Restart(); while (w.ElapsedMilliseconds < 300) { } QueryThreadCycleTime(GetCurrentThread(), out b); each = (b - a) / w.Elapsed.TotalMilliseconds; System.Threading.Thread.CurrentThread.Priority = System.Threading.ThreadPriority.Normal; }
    var h = OpenProcess(0x1000, false, id); if (h == IntPtr.Zero) return 0; ulong c; var ok = QueryProcessCycleTime(h, out c); CloseHandle(h); return ok ? c / each : 0; }
  public static double PerMs() { Took(0); return each; }
  [DllImport("kernel32")] static extern IntPtr OpenThread(uint a, bool i, int t); [DllImport("kernel32")] static extern bool SetThreadPriority(IntPtr h, int p); public static bool Rank(int t, int p) { var h = OpenThread(0x0460, false, t); if (h == IntPtr.Zero) return false; var ok = SetThreadPriority(h, p); CloseHandle(h); return ok; }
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
# Another program, with the usual rank and a window in front. It has three things to do, for 10 seconds: 3 ms of work every 25 ms, as whoever answers something; 3 ms every 25 ms in its window, as whoever types there; and 200 ms once a second, as whoever opens something. How late is it with each?
Add-Type -OutputType WindowsApplication -OutputAssembly "$PWD\others.exe" -ReferencedAssemblies System.Drawing, System.Windows.Forms @"
using System; using System.Collections.Generic; using System.Diagnostics; using System.IO; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
public static class P {
  [DllImport("winmm")] static extern int timeBeginPeriod(int ms); [DllImport("kernel32")] static extern bool QueryThreadCycleTime(IntPtr t, out ulong c); [DllImport("kernel32")] static extern IntPtr GetCurrentThread(); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  static double each; static double x; static Stopwatch sw = Stopwatch.StartNew(); static double Now { get { return sw.Elapsed.TotalMilliseconds; } }
  static void Burn(double ms) { ulong a, b; QueryThreadCycleTime(GetCurrentThread(), out a); var want = (ulong)(ms * each); do { double y = 1; for (int k = 0; k < 2000; k++) y = y * 1.0000001 + 0.5; x = y; QueryThreadCycleTime(GetCurrentThread(), out b); } while (b - a < want); }
  static string Say(List<double> l) { l.Sort(); if (l.Count == 0) return "nothing"; return string.Format("{0:0} | {1:0} | {2:0}", l[l.Count / 2], l[Math.Min(l.Count - 1, l.Count * 95 / 100)], l[l.Count - 1]); }
  [STAThread] public static void Main(string[] a) {
    each = double.Parse(a[0]); timeBeginPeriod(1); List<double> one = new List<double>(), two = new List<double>(), three = new List<double>(); var end = 11000.0;
    var f = new Form { Text = "others", Width = 420, Height = 160, StartPosition = FormStartPosition.Manual, Left = 1300, Top = 780, TopMost = true }; var front = 0; var looks = 0;
    f.Shown += (s, e) => { SetForegroundWindow(f.Handle);
      new Thread(() => { var due = Now + 1000; while (due < end) { var w = due - Now; if (w > 0) Thread.Sleep((int)Math.Ceiling(w)); Burn(3); one.Add(Now - due - 3); due += 25; while (due < Now) due += 25; } }) { IsBackground = true }.Start();
      new Thread(() => { var due = Now + 1010; while (due < end) { var w = due - Now; if (w > 0) Thread.Sleep((int)Math.Ceiling(w)); var d = Now; f.BeginInvoke((Action)(() => { Burn(3); two.Add(Now - d - 3); looks++; if (GetForegroundWindow() == f.Handle) front++; })); due += 25; while (due < Now) due += 25; } }) { IsBackground = true, Priority = ThreadPriority.Highest }.Start();
      new Thread(() => { var due = Now + 1500; while (due < end - 900) { var w = due - Now; if (w > 0) Thread.Sleep((int)Math.Ceiling(w)); var d = Now; Burn(200); three.Add(Now - d); due += 1000; while (due < Now) due += 1000; } File.WriteAllText(a[1], string.Format("3 ms of work are late by {0} ms ({1} times), in a window in front {2} ms ({3} times, {4} in front), 200 ms of work take {5} ms", Say(one), one.Count, Say(two), two.Count, front, Say(three))); Environment.Exit(0); }) { IsBackground = true }.Start(); };
    Application.Run(f); }
}
"@
Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\eat.exe" 'using System.Threading; public static class P { static double x; public static void Main(string[] a) { for (int i = 0; i < int.Parse(a[0]); i++) new Thread(() => { double y = 1; while (true) { for (int k = 0; k < 1000000; k++) y = y * 1.0000001 + 0.5; x = y; } }).Start(); } }'
[Hands]::Sharp(); mkdir .github\probe\films -Force | Out-Null; Get-ChildItem old -Recurse -File | Copy-Item -Destination .github\probe\films; $log = "$PWD\out\seen.txt"; '' | Set-Content $log -Encoding ascii; $server = Start-Process python ".github\probe\films.py `"$log`"" -PassThru -WindowStyle Hidden; $server.PriorityClass = 'High'; (Get-Process -Id $PID).PriorityClass = 'High'
mkdir at-next -Force | Out-Null; $zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C at-next hemo.exe
$who, $films, $loads = $env:ONLY -split '@' | ForEach-Object { , ($_ -split ',') }
foreach ($v in $who | Where-Object { $_ -match '^\d' }) { mkdir "at-$v" -Force | Out-Null; curl.exe -sfL -m 120 -o "$v.zip" "https://github.com/G-man3207/Hemoglobin/releases/download/v$v/hemoglobin-windows-x86_64.zip"; & "$env:SystemRoot\System32\tar.exe" -xf "$v.zip" -C "at-$v" hemo.exe; "${v}: $(& ".\at-$v\hemo.exe" --version)" }
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS; next: $(.\at-next\hemo.exe --version); the screen: $([Glass]::Set(1920, 1080)); $([int][W]::PerMs()) cycles are a millisecond; $((Get-ChildItem .github\probe\films | ForEach-Object { "$($_.Name) $([int]($_.Length / 1000)) kB" }) -join ', ')"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
function costs($program) { $all = @{}; foreach ($x in Get-CimInstance Win32_Process -Filter "Name='$program' OR Name='dwm.exe' OR Name='others.exe'") { $role = if ($x.Name -ne $program) { $x.Name -replace '\.exe' } elseif ($x.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } elseif ($x.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; $all[$role] += [W]::Took($x.ProcessId) }; $all }
function seen($who, $rate) { $l = @(Get-Content $log | Where-Object { $_ -match " $who&" } | Select-Object -Last 11 | ForEach-Object { , ($_ -split '[ &]') }); if ($l.Count -lt 3) { return "no word of it: $(Get-Content $log | Select-Object -Last 1)" }; $a, $b = $l[0], $l[-1]; $s = [double]$b[0] - [double]$a[0]
  "$([Math]::Round(([int]$b[5] - [int]$a[5]) / $s, 1)) of $rate pictures a second on the screen, $([int]$b[6] - [int]$a[6]) left out, longest stand of the page $(($l | Select-Object -Skip 1 | ForEach-Object { [int]$_[7] } | Measure-Object -Maximum).Maximum) ms" }
function other($what) { Remove-Item others.txt -ErrorAction SilentlyContinue; $p = Start-Process .\others.exe "$([W]::PerMs()) `"$PWD\others.txt`"" -PassThru; $null = $p.Handle; $p }
foreach ($n in $loads) { $eat = $null; if ([int]$n) { $eat = Start-Process .\eat.exe $n -PassThru -WindowStyle Hidden; $eat.PriorityClass = 'High'; $eat.ProcessorAffinity = (1 -shl [int]$n) - 1; Start-Sleep 1 }
  "=== $(4 - [int]$n) of 4 processors"; $p = other; $null = $p.WaitForExit(30000); "  no film: $(Get-Content others.txt -ErrorAction SilentlyContinue)"
  foreach ($film in $films) { $sort, $only = if ($film -match '/') { $film -split '/' } else { 'tube', $film }; $file = if ($only -eq 'none') { 'none' } else { (Get-ChildItem .github\probe\films -Filter "$only.*").Name }; $rate = if ($only -eq 'none') { 60 } else { $only -replace '.*-' }; foreach ($x in $who) { $isEdge = $x -eq 'edge'; $program = if ($isEdge) { 'msedge.exe' } else { 'hemo.exe' }; $id = "$x$(Get-Random)"; $url = "http://127.0.0.1:8767/$($sort -replace 'dark', 'glow').html?f=$file&rate=$rate&who=$id$(if ($sort -eq 'dark') { '&noglow' })"
    if ($isEdge) { Start-Process $edge "--user-data-dir=$env:TEMP\tube-edge", '--no-first-run', '--no-default-browser-check', $url } else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\tube-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\at-$($x -replace '-(normal|mend)$')\hemo.exe" $url; $env:LOCALAPPDATA = $was }
    $kind = if ($isEdge) { 'Chrome_WidgetWin_1' } else { 'Hemoglobin' }; foreach ($i in 1..40) { Start-Sleep -Milliseconds 200; $w = [W]::Find($kind); if ($w -ne [IntPtr]::Zero) { break } }; [void][W]::MoveWindow($w, 0, 0, 1920, 1040, $true); Start-Sleep 5
    if ($x -match 'normal|mend') { foreach ($q in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object { $_.CommandLine -match '--page' }) { $r = Get-Process -Id $q.ProcessId; if ($x -match 'normal') { $r.PriorityClass = 'Normal' } else { $r.Threads | Sort-Object StartTime | Select-Object -Skip 2 | ForEach-Object { [void][W]::Rank($_.Id, -2) } } } }
    $ranks = if ($n -eq $loads[0] -and $film -eq $films[0]) { "; ranks: " + ((Get-CimInstance Win32_Process -Filter "Name='$program'" | ForEach-Object { $r = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue; if ($r -and $r.CPU -gt 1.5) { "$(if ($_.CommandLine -match '--(type=[a-z-]+|page|user32)') { $Matches[1] } else { 'browser' }) $(($r.Threads | Group-Object BasePriority | ForEach-Object { "$($_.Count) at $($_.Name)" }) -join ' ')" } }) -join ', ') } else { '' }
    $p = other; $a = costs $program; $t = Get-Date; $busy = [W]::Busy(); $null = $p.WaitForExit(30000); $all = [int](([W]::Busy() - $busy) / ((Get-Date) - $t).TotalSeconds); $b = costs $program; $s = ((Get-Date) - $t).TotalSeconds
    $each = $b.Keys | ForEach-Object { [pscustomobject]@{ role = $_; ms = [int](($b[$_] - $a[$_]) / $s) } } | Where-Object ms -ge 5 | Sort-Object ms -Descending
    "  $film, $x`: $(Get-Content others.txt -ErrorAction SilentlyContinue)"; "      $(seen $id $rate); ms of the processor a second: $(($each | ForEach-Object { "$($_.role) $($_.ms)" }) -join ', '), the whole computer $all$ranks"
    if ($n -eq $loads[0]) { [Hands]::Shot("$PWD\out\$($film -replace '/', '-')-$x.png") }; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
  if ($eat) { Stop-Process $eat -Force } }
Stop-Process $server -Force; exit 0
