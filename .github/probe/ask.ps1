# Which of our processes and threads have to come first so that a page stays smooth while something else uses all of the processor? Their priorities are set from outside here, step by step. And which ones Edge has.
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
function part($who, $what, $s = 9) { Add-Content $log "### ---- $who, $what" -Encoding utf8; Start-Sleep $s }
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class R { [DllImport("kernel32", SetLastError = true)] static extern IntPtr OpenThread(uint a, bool i, int t); [DllImport("kernel32", SetLastError = true)] static extern bool SetThreadPriority(IntPtr h, int p); [DllImport("kernel32")] static extern int GetThreadPriority(IntPtr h); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern int GetThreadDescription(IntPtr h, out IntPtr n);
  public static string Raise(int t, int p) { var h = OpenThread(0x0460, false, t); if (h == IntPtr.Zero) return "no handle " + Marshal.GetLastWin32Error(); var ok = SetThreadPriority(h, p); var e = Marshal.GetLastWin32Error(); var now = GetThreadPriority(h); CloseHandle(h); return ok ? "now " + now : "error " + e; }
  public static string Name(int t) { var h = OpenThread(0x0800, false, t); if (h == IntPtr.Zero) return "?"; IntPtr n; string s = ""; if (GetThreadDescription(h, out n) >= 0) s = Marshal.PtrToStringUni(n); CloseHandle(h); return s; } }
"@
function kinds { Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | ForEach-Object { [pscustomobject]@{ id = $_.ProcessId; kind = if ($_.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; line = $_.CommandLine } } }
function list($names) { foreach ($p in Get-Process $names -ErrorAction SilentlyContinue) { $line = (Get-CimInstance Win32_Process -Filter "ProcessId=$($p.Id)").CommandLine; $kind = if ($line -match '--type=(\S+)') { $Matches[1] } elseif ($line -match '--(page|user32)') { $Matches[1] } else { 'browser' }
    "  $($p.Name) $kind class $($p.PriorityClass), base $($p.BasePriority): $(($p.Threads | Group-Object BasePriority | Sort-Object { [int]$_.Name } | ForEach-Object { "$($_.Count) threads at $($_.Name)" + $(if ([int]$_.Name -gt 8 -and $_.Count -lt 9) { " ($(($_.Group | ForEach-Object { [R]::Name($_.Id) } | Where-Object { $_ }) -join ', '))" }) }) -join '; ')" } }
Start-Process $edge "--user-data-dir=$env:TEMP\load --no-first-run --no-default-browser-check --window-position=0,0 --window-size=700,600 http://127.0.0.1:8765/load.html?who=edge"; Start-Sleep 9; "Edge at rest:"; list 'msedge'
$p = Start-Process .\spin.exe "$(2 * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1; part edge 'as it is'; Stop-Process $p -Force; Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
foreach ($round in 1, 2) {
    Start-Process .\hemo.exe 'http://127.0.0.1:8765/load.html?who=ours'; Start-Sleep 7; [Z]::Hide(); Start-Sleep 1; if ($round -eq 1) { 'ours:'; list 'hemo' }
    $p = Start-Process .\spin.exe "$(2 * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1; part ours '0 as it is'
    $all = kinds; foreach ($x in $all | Where-Object kind -eq 'user32') { (Get-Process -Id $x.id).PriorityClass = 'AboveNormal' }; part ours '1 the process of the windows above normal'
    foreach ($x in $all | Where-Object kind -eq 'browser') { $t = (Get-Process -Id $x.id).Threads | Sort-Object StartTime | Select-Object -First 1; $a = [R]::Raise($t.Id, 1); if ($round -eq 1) { "  main thread of the browser: $a" } }; part ours '2 and the main thread of the browser'
    foreach ($x in $all | Where-Object kind -eq 'page') { $t = (Get-Process -Id $x.id).Threads | Sort-Object StartTime | Select-Object -First 1; $a = [R]::Raise($t.Id, 1); if ($round -eq 1) { "  main thread of a page: $a" } }; part ours '3 and the main threads of pages'
    foreach ($x in $all | Where-Object kind -eq 'page') { foreach ($t in (Get-Process -Id $x.id).Threads) { $null = [R]::Raise($t.Id, 1) } }; part ours '4 and all threads of pages'
    foreach ($x in $all | Where-Object kind -eq 'browser') { foreach ($t in (Get-Process -Id $x.id).Threads) { $null = [R]::Raise($t.Id, 1) } }; part ours '5 and all threads of the browser'
    Stop-Process $p -Force; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
# Only the page, to see what the others are worth.
Start-Process .\hemo.exe 'http://127.0.0.1:8765/load.html?who=ours'; Start-Sleep 7; [Z]::Hide(); Start-Sleep 1; $p = Start-Process .\spin.exe "$(2 * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1
foreach ($x in kinds | Where-Object kind -eq 'page') { $t = (Get-Process -Id $x.id).Threads | Sort-Object StartTime | Select-Object -First 1; $null = [R]::Raise($t.Id, 1) }; part ours '6 only the main threads of pages'; Stop-Process $p -Force; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
Get-Content $log | Where-Object { $_ -match '^### (edge|ours|----)' }; Stop-Process $server -Force; exit 0
