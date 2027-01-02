# WHAT A PAGE IS TOLD OF THE WHEEL for each number of lines that Windows is set to, and for a whole screen: deltaY, deltaMode, wheelDelta, for a notch, a third of one and two at once; and how many notches with Ctrl it takes to zoom. The real Chrome, Edge, and ours (next/, old/ if there).
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class M { [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e); [DllImport("user32")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32")] public static extern bool SetProcessDPIAware(); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int a, int b, uint how); [DllImport("user32", SetLastError = true)] public static extern bool SystemParametersInfo(uint what, uint n, IntPtr p, uint how);
  public static string Title() { var t = new StringBuilder(600); GetWindowTextW(GetForegroundWindow(), t, 600); return t.ToString(); }
  public static void Click(int x, int y) { SetCursorPos(x, y); mouse_event(1, 0, 0, 0, UIntPtr.Zero); Thread.Sleep(80); mouse_event(2, 0, 0, 0, UIntPtr.Zero); mouse_event(4, 0, 0, 0, UIntPtr.Zero); }
  public static void Turn(int by) { mouse_event(0x800u, 0, 0, by, UIntPtr.Zero); } public static void Hold(byte k, bool down) { keybd_event(k, 0, down ? 0u : 2u, UIntPtr.Zero); Thread.Sleep(60); } public static void Key(byte k) { Hold(k, true); Hold(k, false); } }
"@
$null = [M]::SetProcessDPIAware(); "$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$web = Start-Process python '-m http.server 8771 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2; $u = 'http://127.0.0.1:8771/told.html'
foreach ($x in 'next', 'old') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" hemo.exe; "$x`: $(& ".\p-$x\hemo.exe" --version)" } }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; "Chrome $((Get-Item $chrome).VersionInfo.ProductVersion), Edge $((Get-Item $edge).VersionInfo.ProductVersion)"
$whole = [uint32]::MaxValue; function Lines($n) { $null = [M]::SystemParametersInfo(0x69, $n, [IntPtr]::Zero, 3); Start-Sleep -Milliseconds 400 }
function Said { ([M]::Title() -replace ' [-\u2014] .*') }
foreach ($who in 'Chrome', 'Edge', 'next', 'old') {
  if ($who -in 'next', 'old') { if (-not (Test-Path ".\p-$who\hemo.exe")) { continue }; $env:LOCALAPPDATA = "$PWD\h-$who"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\p-$who\hemo.exe" $u } else { Start-Process $(if ($who -eq 'Edge') { $edge } else { $chrome }) "--user-data-dir=$env:TEMP\w-$who", '--no-first-run', '--no-default-browser-check', '--window-position=0,0', '--window-size=1000,760', $u }
  Start-Sleep 8; $null = [M]::SetWindowPos([M]::GetForegroundWindow(), [IntPtr]::Zero, 0, 0, 1000, 700, 0x40); Start-Sleep 1; [M]::Click(600, 500); Start-Sleep 1; "=== $who, '$([M]::Title())'"
  foreach ($n in 1, 2, 3, 5, 10, $whole) { Lines $n; $name = if ($n -eq $whole) { 'one screen' } else { "$n lines" }
    foreach ($by in @('a notch down', -120), @('a notch up', 120), @('two at once', -240), @('a third of one', -40)) { [M]::Key(0x52); Start-Sleep -Milliseconds 700; [M]::Turn($by[1]); Start-Sleep -Milliseconds 1400; "    $name, $($by[0]): $(Said)" }
    [M]::Key(0x52); Start-Sleep -Milliseconds 700; $sizes = @(); [M]::Hold(0x11, $true); foreach ($i in 1..4) { [M]::Turn(120); Start-Sleep -Milliseconds 900; $sizes += if ((Said) -match 'size ([\d.]+)') { $Matches[1] } else { '?' } }; [M]::Key(0x30); [M]::Hold(0x11, $false); Start-Sleep -Milliseconds 900; "    $name, four notches up with Ctrl: $($sizes -join ' '); told $((Said) -replace ' went.*')" }
  Lines 3; Get-Process hemo, chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 2 }
Stop-Process $web -Force -ErrorAction SilentlyContinue; exit 0
