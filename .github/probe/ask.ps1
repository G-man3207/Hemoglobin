# Something else uses all of the processor, as a compiler does, or the scanner for viruses: how many pictures, timers and turns of workers does a page get then, in ours and in Edge, in front and beside another window?
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Z { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
# A program of its own that spins on so many threads, with the usual priority of Windows.
Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\spin.exe" @"
using System.Threading; public static class P { static double x; public static void Main(string[] a) { for (int i = 0; i < int.Parse(a[0]); i++) new Thread(() => { double y = 1; while (true) { for (int k = 0; k < 1000000; k++) y = y * 1.0000001 + 0.5; x = y; } }).Start(); } }
"@
[Hands]::Sharp(); $log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; $server.PriorityClass = 'High'; Start-Sleep 2; [Z]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $cores = [Environment]::ProcessorCount; "$cores processors"; (Get-Process -Id $PID).PriorityClass = 'High'
function part($who, $what, $s = 7) { Add-Content $log "### ---- $who, $what" -Encoding utf8; Start-Sleep $s }
foreach ($who in 'edge', 'ours', 'edge', 'ours') {
    $url = "http://127.0.0.1:8765/load.html?who=$who"; if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\load --no-first-run --no-default-browser-check --window-position=0,0 --window-size=700,600 $url" } else { Start-Process .\hemo.exe $url }; Start-Sleep 7; [Z]::Hide(); Start-Sleep 1
    part $who 'nothing else runs'
    foreach ($n in 1, 2) { $p = Start-Process .\spin.exe "$($n * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1; part $who "$($n * $cores) threads spin"; Stop-Process $p -Force; Start-Sleep 1 }
    $pad = Start-Process notepad -PassThru; Start-Sleep 2; $p = Start-Process .\spin.exe "$(2 * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1; part $who "$(2 * $cores) threads spin, and another window is in front"; Stop-Process $p, $pad -Force
    Add-Content $log "### ---- end" -Encoding utf8; Get-Process hemo, msedge, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Get-Content $log | Where-Object { $_ -match '^### (edge|ours|----)' }; Stop-Process $server -Force; exit 0
