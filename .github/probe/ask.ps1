# HOW FAR A PAGE IS for Page Down, the space key and a wheel that is set to "one screen at a time" in Windows, in windows of five heights and in boxes of 200 and 40 pixels; and how far one notch goes where it is set to so many lines that they are more than what shows, and one message of several notches, as wheels that spin freely send them. The real Chrome, Edge, and ours (next/, old/ if there).
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class M { [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e); [DllImport("user32")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32")] public static extern bool SetProcessDPIAware(); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int a, int b, uint how); [DllImport("user32", SetLastError = true)] public static extern bool SystemParametersInfo(uint what, uint n, IntPtr p, uint how); [DllImport("user32")] static extern bool ClientToScreen(IntPtr w, int[] p); [DllImport("user32")] static extern bool GetClientRect(IntPtr w, int[] r);
  public static string Title() { var t = new StringBuilder(400); GetWindowTextW(GetForegroundWindow(), t, 400); return t.ToString(); }
  public static int[] Client() { var w = GetForegroundWindow(); var r = new int[4]; var p = new int[2]; GetClientRect(w, r); ClientToScreen(w, p); return new[] { p[0], p[1], r[2], r[3] }; }
  public static void To(int x, int y) { SetCursorPos(x, y); mouse_event(1, 0, 0, 0, UIntPtr.Zero); Thread.Sleep(80); } public static void Click(int x, int y) { To(x, y); mouse_event(2, 0, 0, 0, UIntPtr.Zero); mouse_event(4, 0, 0, 0, UIntPtr.Zero); }
  public static void Turn(int by) { mouse_event(0x800u, 0, 0, by, UIntPtr.Zero); } public static void Key(byte k) { keybd_event(k, 0, 0, UIntPtr.Zero); Thread.Sleep(30); keybd_event(k, 0, 2, UIntPtr.Zero); } }
"@
$null = [M]::SetProcessDPIAware(); "$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$web = Start-Process python '-m http.server 8771 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2; $u = 'http://127.0.0.1:8771/pages.html'
foreach ($x in 'next', 'old') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" hemo.exe; "$x`: $(& ".\p-$x\hemo.exe" --version)" } }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; $edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; "Chrome $((Get-Item $chrome).VersionInfo.ProductVersion), Edge $((Get-Item $edge).VersionInfo.ProductVersion)"
$whole = [uint32]::MaxValue; function Lines($n) { $null = [M]::SystemParametersInfo(0x69, $n, [IntPtr]::Zero, 3); Start-Sleep -Milliseconds 400 }
function Said { ([M]::Title() -replace ' [-\u2014] .*') }
# Puts all back, moves the mouse over the page, the box of 200 or the one of 40, does it, and says where things are then.
function Goes($what, $where, $do) { $c = [M]::Client(); $foot = $c[1] + $c[3]; $h = $script:high; $y = switch ($where) { 'page' { $foot - 40 } 'b' { $foot - $h + 100 } 'c' { $foot - $h + 250 } }; [M]::To($c[0] + $(if ($where -eq 'page') { 700 } else { 100 }), $y); [M]::Key(0x52); Start-Sleep -Milliseconds 700; & $do; Start-Sleep -Milliseconds 1500; "    $what, over $where`: $(Said)" }
foreach ($who in 'Chrome', 'Edge', 'next', 'old') {
  if ($who -in 'next', 'old') { if (-not (Test-Path ".\p-$who\hemo.exe")) { continue }; $env:LOCALAPPDATA = "$PWD\h-$who"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\p-$who\hemo.exe" $u } else { Start-Process $(if ($who -eq 'Edge') { $edge } else { $chrome }) "--user-data-dir=$env:TEMP\w-$who", '--no-first-run', '--no-default-browser-check', '--window-position=0,0', '--window-size=1000,760', $u }
  Start-Sleep 8; "=== $who, '$([M]::Title())'"
  foreach ($tall in 760, 700, 640, 560, 480) { $null = [M]::SetWindowPos([M]::GetForegroundWindow(), [IntPtr]::Zero, 0, 0, 1000, $tall, 0x40); Start-Sleep 1; $c = [M]::Client(); [M]::Click($c[0] + 700, $c[1] + $c[3] - 40); [M]::Key(0x52); Start-Sleep -Milliseconds 600; [M]::Turn(-120); Start-Sleep -Milliseconds 1200; $high = if ((Said) -match ' of (\d+),') { [int]$Matches[1] } else { 500 }; "  a window of $tall, the page has $high"
    Goes 'Page Down' 'page' { [M]::Key(0x22) }; Goes 'Space' 'page' { [M]::Key(0x20) }; Lines $whole; Goes 'one screen' 'page' { [M]::Turn(-120) }; Lines 3 }
  $null = [M]::SetWindowPos([M]::GetForegroundWindow(), [IntPtr]::Zero, 0, 0, 1000, 700, 0x40); Start-Sleep 1; [M]::Key(0x52); Start-Sleep -Milliseconds 600; [M]::Turn(-120); Start-Sleep -Milliseconds 1200; $high = if ((Said) -match ' of (\d+),') { [int]$Matches[1] } else { 500 }; "  a window of 700, the page has $high"
  Lines $whole; foreach ($w in 'b', 'c') { Goes 'one screen' $w { [M]::Turn(-120) } }
  foreach ($n in 3, 10, 30, 100) { Lines $n; foreach ($w in 'page', 'b', 'c') { Goes "$n lines, a notch" $w { [M]::Turn(-120) } } }
  Lines 30; foreach ($w in 'page', 'b') { Goes '30 lines, two notches 60 ms apart' $w { [M]::Turn(-120); Start-Sleep -Milliseconds 60; [M]::Turn(-120) } }
  Lines 3; foreach ($by in 2, 5, 12) { foreach ($w in 'page', 'b', 'c') { Goes "3 lines, $by notches in one message" $w { [M]::Turn(-120 * $by) } } }
  Get-Process hemo, chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 2 }
Stop-Process $web -Force -ErrorAction SilentlyContinue; exit 0
