# How even the steps of a page are while the wheel turns or two fingers move on it, by the page's own word, in ours (old/ and next/) and in Edge: fine turns of 24 of the 120 of a notch each 8 ms, as a
# touchpad gives them to programs that know nothing of touchpads, the same with some noise, larger ones each 16 ms, and notches.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Turn {
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, uint a, IntPtr b, uint how);
  public static bool Animate() { return SystemParametersInfoW(0x1043, 0, (IntPtr)1, 3); }
  /// As exactly as it goes: the last two milliseconds are waited for without sleep.
  public static void Go(int times, int each, double pause, int noise, int late) { timeBeginPeriod(1); Thread.CurrentThread.Priority = ThreadPriority.Highest; SetCursorPos(400, 400); var r = new Random(3); var w = System.Diagnostics.Stopwatch.StartNew(); for (int i = 1; i <= times; i++) { double due = i * pause + (late > 0 ? r.NextDouble() * late : 0); while (w.Elapsed.TotalMilliseconds < due) { if (due - w.Elapsed.TotalMilliseconds > 2) Thread.Sleep(1); } mouse_event(0x800, 0, 0, each + (noise > 0 ? r.Next(-noise, noise + 1) : 0), IntPtr.Zero); } Thread.CurrentThread.Priority = ThreadPriority.Normal; }
}
'@
[Hands]::Sharp(); "animations on: $([Turn]::Animate())"
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in @('one', 'old'), @('two', 'next')) { $zip = Get-ChildItem $x[1] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[0] hemo.exe; "$($x[0]) ($($x[1])/): $(& ".\$($x[0])\hemo.exe" --version)" } }
"$((Get-CimInstance Win32_Processor | Select-Object -First 1).Name), $((Get-CimInstance Win32_OperatingSystem).Caption)"
$ways = @('fine, each 8 ms', 300, -24, 8, 0, 0), @('fine, each 7 ms', 340, -24, 7, 0, 0), @('fine with noise, each 8 ms and up to 3 later', 300, -24, 8, 5, 3), @('each 16 ms', 160, -48, 16, 0, 0), @('notches, each 100 ms', 30, -120, 100, 0, 0)
foreach ($x in 'one', 'two', 'Edge') {
  $url = "http://127.0.0.1:8765/even.html?who=$x"
  if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\even-edge", '--no-first-run', '--no-default-browser-check', '--window-size=1000,700', '--window-position=10,10', $url }
  else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\even-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $url; $env:LOCALAPPDATA = $was }
  Start-Sleep 7; if ($x -ne 'Edge') { [Hands]::Restore(); Start-Sleep 1 }
  foreach ($w in $ways) { $n = @(Select-String -Path $log -Pattern "### $x ").Count; [Turn]::Go($w[1], $w[2], $w[3], $w[4], $w[5]); foreach ($i in 1..60) { Start-Sleep -Milliseconds 100; if (@(Select-String -Path $log -Pattern "### $x ").Count -gt $n) { break } }; "$x, $($w[0]): $((Get-Content $log -Encoding utf8 | Where-Object { $_ -match "### $x " } | Select-Object -Last 1) -replace '^.*?### \S+ \d+: ')" }
  [Hands]::Shot("$PWD\out\$x.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Stop-Process $server -Force
exit 0
