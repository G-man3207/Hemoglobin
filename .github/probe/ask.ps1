# WHAT A PAGE COSTS WHILE IT WORKS, BY KIND OF PROCESS (old/ beside next/, in turns): ms of the processor in each second by cycles, and how many pictures the page made. The page is beats.html (of probe-late).
$env:ONLY = 'mode=whole&w=0.8 5'
# ONLY='mode=whole&w=0 6': its query, and how many turns. The screen is as GitHub has it, 1920x1080 at 60 a second, the window as large as it.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor).Name)"; Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); [DllImport("kernel32")] static extern bool QueryProcessCycleTime(IntPtr p, out ulong c); [DllImport("kernel32")] static extern bool QueryThreadCycleTime(IntPtr t, out ulong c); [DllImport("kernel32")] static extern IntPtr GetCurrentThread();
  static double each; public static double Took(int id) {
    if (each == 0) { ulong a, b; var w = System.Diagnostics.Stopwatch.StartNew(); System.Threading.Thread.CurrentThread.Priority = System.Threading.ThreadPriority.Highest; QueryThreadCycleTime(GetCurrentThread(), out a); w.Restart(); while (w.ElapsedMilliseconds < 300) { } QueryThreadCycleTime(GetCurrentThread(), out b); each = (b - a) / w.Elapsed.TotalMilliseconds; System.Threading.Thread.CurrentThread.Priority = System.Threading.ThreadPriority.Normal; }
    var h = OpenProcess(0x1000, false, id); if (h == IntPtr.Zero) return 0; ulong c; var ok = QueryProcessCycleTime(h, out c); CloseHandle(h); return ok ? c / each : 0; }
  public static double PerMs() { Took(0); return each; }
}
"@
foreach ($x in @('old', 'one'), @('next', 'two')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir $x[1] -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[1] }
function middle($all) { $s = @($all | Sort-Object); if ($s.Count) { '{0:0.0}' -f $s[[int][Math]::Floor($s.Count / 2)] } else { '-' } }
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass { [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] public static extern IntPtr GetForegroundWindow();
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; } }
"@
"the screen: $([Glass]::Set(1920, 1080))"; $query, $turns = $env:ONLY -split ' '; $turns = if ($turns) { [int]$turns } else { 6 }
$log = "$PWD\out\cost.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; $null = [W]::Took($PID); $rows = @()
foreach ($k in 1..$turns) { foreach ($x in $(if ($k % 2) { 'one', 'two' } else { 'two', 'one' })) { $from = @(Get-Content $log).Count; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\p-$x"; mkdir $env:LOCALAPPDATA -Force | Out-Null; $null = Start-Process "$PWD\$x\hemo.exe" "http://127.0.0.1:8765/beats.html?hz=60&t=14000&$query" -PassThru; $env:LOCALAPPDATA = $was
  Start-Sleep 3; $null = [Glass]::ShowWindow([Glass]::GetForegroundWindow(), 3); Start-Sleep 2; $who = @{}; foreach ($p in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'") { $who[[int]$p.ProcessId] = if ($p.CommandLine -match '--([a-z0-9]+)') { $Matches[1] } else { 'browser' } }
  $before = @{}; $c = [Diagnostics.Stopwatch]::StartNew(); foreach ($id in $who.Keys) { $before[$id] = [W]::Took($id) }; Start-Sleep 8; $sums = @{}; foreach ($id in $who.Keys) { $sums[$who[$id]] += [W]::Took($id) - $before[$id] }; $s = $c.Elapsed.TotalSeconds
  foreach ($i in 1..40) { $said = @(Get-Content $log | Select-Object -Skip $from | Where-Object { $_ -match '"gaps"' }); if ($said) { break }; Start-Sleep -Milliseconds 300 }; $o = if ($said) { $said[0] | ConvertFrom-Json }; $n = if ($o) { $o.n * 1000 / $o.ms } else { 0 }
  $rows += @{ x = $x; n = $n; all = ($sums.Values | Measure-Object -Sum).Sum / $s; page = $sums.page / $s; browser = $sums.browser / $s; user32 = $sums.user32 / $s }; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
foreach ($x in 'one', 'two') { $mine = @($rows | Where-Object { $_.x -eq $x }); "  $x ($(& "$PWD\$x\hemo.exe" --version)): $(middle @($mine | ForEach-Object { $_.n })) pictures a second; ms a second: " + (@(foreach ($w in 'all', 'page', 'browser', 'user32') { "$w $(middle @($mine | ForEach-Object { $_[$w] })) ($(@($mine | ForEach-Object { '{0:0}' -f $_[$w] }) -join ' '))" }) -join ', ') }
Stop-Process $server -Force; exit 0
