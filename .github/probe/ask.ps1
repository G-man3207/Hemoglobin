# A tablet, or a laptop without its keyboard: does the keyboard of Windows come up when a finger taps into a field, in ours and in Edge, does it go again, and can one still see the field?
$env:ONLY = 'first'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\pen.cs -ReferencedAssemblies System.Drawing
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class T {
  [StructLayout(LayoutKind.Sequential)] public struct Box { public int l, t, r, b; }
  [ComImport, Guid("5752238b-24f0-495a-82f1-2fd593056796"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IPane { [PreserveSig] int Advise(IntPtr w, IntPtr h, out int c); [PreserveSig] int AdviseWindow(IntPtr w, IntPtr h, out int c); [PreserveSig] int Unadvise(int c); [PreserveSig] int Location(out Box r); }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
  [DllImport("user32")] static extern bool InitializeTouchInjection(uint most, uint shows); [DllImport("user32", SetLastError = true)] static extern bool InjectTouchInput(uint count, byte[] all); [DllImport("user32")] static extern int GetSystemMetrics(int i); [DllImport("user32")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  static IPane pane; static bool ready;
  /// Where the keyboard on the screen is, or nothing.
  public static string Where() { try { if (pane == null) pane = (IPane)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("d5120aa3-46ba-44c5-822d-ca8092c1fc72"))); Box r; int e = pane.Location(out r); return e != 0 ? "error " + e.ToString("x") : r.b == r.t ? "no keyboard" : "KEYBOARD at " + r.l + "," + r.t + " to " + r.r + "," + r.b; } catch (Exception e) { return e.Message; } }
  public static string Kind() { return "touch " + GetSystemMetrics(94).ToString("x") + ", fingers " + GetSystemMetrics(95) + ", tablet mode " + (GetSystemMetrics(0x2003) == 0); }
  /// A finger on this point of the screen.
  public static string Tap(int x, int y) { SetThreadDpiAwarenessContext((IntPtr)(-4)); if (!ready) ready = InitializeTouchInjection(10, 1); var said = "";
    for (int k = 0; k <= 4; k++) { var all = new byte[144]; Action<int, int> put = (at, v) => BitConverter.GetBytes(v).CopyTo(all, at); put(0, 2); put(12, k == 0 ? 0x10006 : k == 4 ? 0x40000 : 0x20006); put(32, x); put(36, y); put(100, 1); put(104, x - 2); put(108, y - 2); put(112, x + 2); put(116, y + 2); if (!InjectTouchInput(1, all)) said += " no finger: " + Marshal.GetLastWin32Error(); Thread.Sleep(16); } return said; }
}
"@
[Hands]::Sharp(); function hands { $all = @($args | ForEach-Object { $_ }); try { [Hands]::Do($all) } catch { calm; Start-Sleep 1; $null = [T]::Tap(700, 420); Start-Sleep 1; try { [Hands]::Do($all) } catch { "  (a terminal is in front)" } } }
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version); $([T]::Kind())"; Get-Service TabletInputService, TextInputManagementService -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name): $($_.Status), $($_.StartType)" }
$k = 'HKCU:\Software\Microsoft\TabletTip\1.7'; if (!(Test-Path $k)) { New-Item $k -Force | Out-Null }; foreach ($v in @('EnableDesktopModeAutoInvoke', 1), @('TipbandDesiredVisibility', 1), @('TouchKeyboardTapInvoke', 2), @('DisableNewKeyboardExperience', 0)) { Set-ItemProperty $k $v[0] $v[1] -Type DWord }
foreach ($s in 'TabletInputService', 'TextInputManagementService') { if (Get-Service $s -ErrorAction SilentlyContinue) { try { Set-Service $s -StartupType Manual -ErrorAction Stop; Start-Service $s -ErrorAction Stop; "$s runs" } catch { "$s`: $($_.Exception.Message)" } } }
Get-Process TabTip, TextInputHost, ctfmon -ErrorAction SilentlyContinue | ForEach-Object { "runs: $($_.Name)" }
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; foreach ($i in 1..40) { Start-Sleep -Milliseconds 500; try { if ((Invoke-WebRequest http://127.0.0.1:8765/tapped.html -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200) { break } } catch {} }; [T]::Hide()
# Once those questions are gone, Windows 11 opens the start menu.
Start-Sleep 2; if ([Hands]::Front() -match 'CoreWindow') { hands key escape wait 1000 }; "in front: $([Hands]::Front())"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
# On GitHub's ARM computers a terminal comes up now and then that wants to install Linux.
function calm { Get-Process wsl, wslhost -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; [T]::Hide() }
function look($what, $name) { "  $what`: $([T]::Where())"; [Hands]::Shot("$PWD\out\$name.png") }
# ONLY='first': the very first tap after each of five starts, and which one after that brings it.
if ($env:ONLY -eq 'first') { foreach ($turn in 1..5) { foreach ($who in 'ours', 'edge') {
    [T]::Hide(); $url = "http://127.0.0.1:8765/tapped.html?who=$who$turn"; if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\tapped --no-first-run --no-default-browser-check --start-maximized $url" } else { Start-Process .\hemo.exe $url }
    Start-Sleep 7; if ([Hands]::Front() -match 'CoreWindow') { hands key escape wait 1000 }; if ($who -eq 'ours') { hands key win+up wait 1500 }; [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point 500, 400; [Hands]::Do(@('by', 3, 3, 'by', 3, 3)); Start-Sleep 1; $c = [System.Windows.Forms.Cursor]::Position
    $m = [regex]::Matches((Get-Content $log -Raw), "$who$turn`: mouse (-?\d+) (-?\d+) z (\d+) (\d+)") | Select-Object -Last 1; if (!$m) { "$who $turn`: no answer: $([Hands]::Front())"; continue }; $x0 = $c.X - [int]$m.Groups[1].Value; $y0 = $c.Y - [int]$m.Groups[2].Value
    $said = foreach ($k in 1..4) { calm; $null = [T]::Tap($x0 + $(if ($k % 2) { 170 } else { 560 }), $y0 + $(if ($k % 2) { 80 } else { 260 })); $w = [System.Diagnostics.Stopwatch]::StartNew(); $there = @(); $was = ''; while ($w.ElapsedMilliseconds -lt 2500) { $now = [T]::Where() -replace ' at.*'; if ($now -ne $was) { $there += "$now at $($w.ElapsedMilliseconds)"; $was = $now }; Start-Sleep -Milliseconds 15 }; "$(if ($k % 2) { 'in the field' } else { 'on nothing' }): $($there -join ', ')" }
    "$who $turn`: $($said -join ' | ')"; [Hands]::Shot("$PWD\out\$who-$turn.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
  Get-Content $log | Where-Object { $_ -match '^### \d' }; Stop-Process $server -Force; exit 0 }
foreach ($who in 'ours', 'edge') {
    if ($who -eq 'ours' -and !$zip) { continue }
    "=== $who"; [T]::Hide(); $url = "http://127.0.0.1:8765/tapped.html?who=$who"
    if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\tapped --no-first-run --no-default-browser-check --start-maximized $url" } else { Start-Process .\hemo.exe $url }
    Start-Sleep 9; if ([Hands]::Front() -match 'CoreWindow') { hands key escape wait 1000 }; if ($who -eq 'ours') { hands key win+up wait 1500 }; [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point 500, 400; hands key shift; [Hands]::Do(@('by', 3, 3, 'by', 3, 3)); Start-Sleep 1; $c = [System.Windows.Forms.Cursor]::Position
    $m = [regex]::Matches((Get-Content $log -Raw), "$who`: mouse (-?\d+) (-?\d+) z (\d+) (\d+)") | Select-Object -Last 1; if (!$m) { "  no answer: $([Hands]::Front())"; [Hands]::Shot("$PWD\out\$who-lost.png"); continue }
    $x0, $y0, $zx, $zy = 1..4 | ForEach-Object { [int]$m.Groups[$_].Value }; $x0 = $c.X - $x0; $y0 = $c.Y - $y0; "  the page begins at $x0 $y0"
    function tap($x, $y) { calm; $s = [T]::Tap($x0 + $x, $y0 + $y); if ($s) { "  $s" }; Start-Sleep 3 }
    foreach ($size in 'large', 'small') {
        if ($size -eq 'small') { calm; $null = [T]::Tap($x0 + 560, $y0 + 260); Start-Sleep 1; [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point 500, 300; hands key win+down wait 1500; [Hands]::Do(@('by', 3, 3, 'by', 3, 3)); Start-Sleep 1; $c = [System.Windows.Forms.Cursor]::Position; $m = [regex]::Matches((Get-Content $log -Raw), "$who`: mouse (-?\d+) (-?\d+) z (\d+) (\d+)") | Select-Object -Last 1; $x0 = $c.X - [int]$m.Groups[1].Value; $y0 = $c.Y - [int]$m.Groups[2].Value; $zy = [int]$m.Groups[4].Value; "  a smaller window, the page begins at $x0 $y0" }
        calm; look "before, $size" "$who-$size-0"; tap 170 80; look 'a finger in the field above' "$who-$size-1"; tap 170 80; look 'once more' "$who-$size-2"; tap 170 200; look 'on the button' "$who-$size-3"
        foreach ($x in @('the field for numbers', 770, 140), @('the password', 170, 140), @('what is editable', 470, 80), @('the field below', $zx, $zy), @('the e-mail further down', 770, 500)) {
            tap $x[1] $x[2]; look "in $($x[0])" "$who-$size-$($x[0] -replace '\W', '-')"; if ($x[0] -match 'e-mail') { $null = [T]::Tap(130, 540); Start-Sleep 1; look "  and the letter q there" "$who-$size-q" }
            hands key escape wait 300; $null = [T]::Tap($x0 + 560, $y0 + 260); Start-Sleep 2; look 'on nothing' "$who-$size-nothing" }
        foreach ($x in @('the field above', 170, 80), @('the password', 170, 140)) { calm; [Pen]::Do($x0, $y0, @('near', $x[1], $x[2], 'wait', 100, 'down', $x[1], $x[2], 512, 'wait', 60, 'up', 'wait', 60, 'away')); Start-Sleep 3; look "A PEN in $($x[0])" "$who-$size-pen-$($x[0] -replace '\W', '-')"; [Pen]::Do($x0, $y0, @('near', 560, 260, 'wait', 60, 'down', 560, 260, 512, 'wait', 60, 'up', 'wait', 60, 'away')); Start-Sleep 2; look 'the pen on nothing' "$who-$size-nothing" }
        $null = [T]::Tap(400, $(if ($who -eq 'edge') { $y0 - 20 } else { $y0 - 24 })); Start-Sleep 3; look 'in the address bar' "$who-$size-address"; $null = [T]::Tap($x0 + 560, $y0 + 260); Start-Sleep 2; look 'on nothing' "$who-$size-end"
    }
    [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point ($x0 + 170), ($y0 + 80); [Hands]::Do(@('by', 1, 1)); Add-Type -MemberDefinition '[DllImport("user32")] public static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);' -Name M -Namespace U -ErrorAction SilentlyContinue; [U.M]::mouse_event(2, 0, 0, 0, [IntPtr]::Zero); [U.M]::mouse_event(4, 0, 0, 0, [IntPtr]::Zero); Start-Sleep 2; look 'the mouse in the field above' "$who-mouse"
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; look 'closed' "$who-14"
}
Get-Content $log | Where-Object { $_ -match '^### \d' }; Stop-Process $server -Force; exit 0
