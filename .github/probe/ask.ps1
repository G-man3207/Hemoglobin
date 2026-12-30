# WHAT A START COSTS, BY PROCESS (old/ beside next/, in turns, 30 each): ms of the processor by cycles (the clock's ticks of 15.6 ms are too coarse) until the page's script has run, 0.7 s and 3 s later.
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
'<title>wait</title><script>document.title = "ran"</script>' | Set-Content .github\probe\ran.html; $server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2; $null = [W]::Took($PID); $all = @{}; $rows = @()
function look($x, $when, $k) { $ids = @(Get-Process hemo -ErrorAction SilentlyContinue | ForEach-Object { @{ id = $_.Id; ms = [W]::Took($_.Id); threads = $_.Threads.Count } }); if ($k -lt 3) { return $ids }; foreach ($p in $ids) { $p.when = $when; $p.x = $x; $p.k = $k }; $script:rows += $ids; return $ids }
foreach ($k in 0..32) { foreach ($x in $(if ($k % 2) { 'one', 'two' } else { 'two', 'one' })) { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\p-$x"; mkdir $env:LOCALAPPDATA -Force | Out-Null; $c = [Diagnostics.Stopwatch]::StartNew(); $null = Start-Process "$PWD\$x\hemo.exe" 'http://127.0.0.1:8765/ran.html' -PassThru; $env:LOCALAPPDATA = $was
  while ($c.ElapsedMilliseconds -lt 8000 -and [Hands]::Title() -notmatch '^ran') { Start-Sleep -Milliseconds 1 }; $null = look $x '0 there' $k; Start-Sleep -Milliseconds 700; $null = look $x '1 0.7 s' $k; Start-Sleep -Milliseconds 2300; $null = look $x '2 3 s' $k
  if ($k -ge 3) { $who = @{}; foreach ($p in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'") { $who[[int]$p.ProcessId] = if ($p.CommandLine -match '--([a-z0-9]+)') { $Matches[1] } else { 'browser' } }; foreach ($r in $rows) { if ($r.k -eq $k -and $r.x -eq $x) { $r.who = "$($who[[int]$r.id])" } } }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep -Milliseconds 300 } }
foreach ($when in '0 there', '1 0.7 s', '2 3 s') { foreach ($x in 'one', 'two') { $mine = @($rows | Where-Object { $_.when -eq $when -and $_.x -eq $x }); $sums = @($mine | Group-Object { $_.k } | ForEach-Object { ($_.Group | ForEach-Object { $_.ms } | Measure-Object -Sum).Sum }); $kinds = @($mine | ForEach-Object { $_.who } | Sort-Object -Unique)
  "  $when ${x}: all $(middle $sums) ms; " + (@(foreach ($w in $kinds) { $of = @($mine | Where-Object { $_.who -eq $w }); "$(if ($w) { $w } else { 'gone' }) $(middle @($of | Group-Object { $_.k } | ForEach-Object { ($_.Group | ForEach-Object { $_.ms } | Measure-Object -Sum).Sum })) ($('{0:0.0}' -f ($of.Count / [Math]::Max(1, $sums.Count))) of them)" }) -join ', ') } }
Stop-Process $server -Force; exit 0
