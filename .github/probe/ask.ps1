# Whether Windows 11 gives the pages of ours the fine clock that they ask for: it may leave that out for processes that show no window. In the middle the script says for each of them that it may not (SetProcessInformation, ProcessPowerThrottling, IGNORE_TIMER_RESOLUTION off).
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class F { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  [DllImport("kernel32", SetLastError = true)] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); [DllImport("kernel32", SetLastError = true)] static extern bool SetProcessInformation(IntPtr p, int what, uint[] s, uint n); [DllImport("kernel32", SetLastError = true)] static extern bool GetProcessInformation(IntPtr p, int what, uint[] s, uint n);
  [DllImport("ntdll")] static extern int NtQueryTimerResolution(out uint most, out uint least, out uint now);
  public static string Clock() { uint a, b, c; NtQueryTimerResolution(out a, out b, out c); return (c / 10000.0).ToString("0.0") + " ms"; }
  public static string Look(int id) { var h = OpenProcess(0x1000, false, id); var s = new uint[] { 1, 0, 0 }; var ok = GetProcessInformation(h, 4, s, 12); var e = Marshal.GetLastWin32Error(); CloseHandle(h); return ok ? "control " + s[1] + ", state " + s[2] : "error " + e; }
  public static string Exact(int id) { var h = OpenProcess(0x1200, false, id); if (h == IntPtr.Zero) return "no handle " + Marshal.GetLastWin32Error(); var ok = SetProcessInformation(h, 4, new uint[] { 1, 4, 0 }, 12); var e = Marshal.GetLastWin32Error(); CloseHandle(h); return ok ? "done" : "error " + e; } }
"@
[Hands]::Sharp(); $log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 3; [F]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version)"
foreach ($round in 1, 2) { Start-Process .\hemo.exe "http://127.0.0.1:8765/fine.html?who=ours$round"; Start-Sleep 4; [F]::Hide()
  foreach ($i in 1..60) { Start-Sleep -Milliseconds 500; if ((Get-Content $log) -match "ours$round`: round 7") { break } }
  foreach ($p in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'") { $kind = if ($p.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; $was = [F]::Look($p.ProcessId); if ($kind -eq 'page') { "  $((Get-Date).ToUniversalTime().ToString('HH:mm:ss')) $kind $($p.ProcessId): $was, made exact: $([F]::Exact($p.ProcessId)), now $([F]::Look($p.ProcessId)); the clock of the system $([F]::Clock())" } }
  foreach ($i in 1..60) { Start-Sleep -Milliseconds 500; if ((Get-Content $log) -match "ours$round`: done") { break } }; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
$edge = Get-ChildItem "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; Start-Process $edge.FullName "--user-data-dir=$env:TEMP\fine --no-first-run --no-default-browser-check http://127.0.0.1:8765/fine.html?who=edge"; foreach ($i in 1..80) { Start-Sleep -Milliseconds 500; if ((Get-Content $log) -match 'edge: done') { break } }
Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Get-Content $log | Where-Object { $_ -match '^### \d' }; Stop-Process $server -Force; exit 0
