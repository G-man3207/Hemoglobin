# A pen that pretends, in the build in next/ and in Edge: what a page hears of it, how soon, a line with pressure, its side button, its rubber, text, dragging, our tabs and the frame.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\pen.cs -ReferencedAssemblies System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class L {
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  public static void Front(IntPtr w) { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } keybd_event(0x12, 0, 0, IntPtr.Zero); ShowWindow(w, 9); SetForegroundWindow(w); keybd_event(0x12, 0, 2, IntPtr.Zero); System.Threading.Thread.Sleep(600); }
}
"@
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$script:from = 0
function said($what) { Start-Sleep -Milliseconds 500; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -and $_ -notmatch '^###' }); $o = @($all | Select-Object -Skip $script:from); $script:from = $all.Count; "--- $what"; $o | ForEach-Object { "    $_" } }
function pen { [Pen]::Do($script:o[0], $script:o[1], @($args | ForEach-Object { $_ })) }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
foreach ($b in @(@('ours', "$PWD\hemo.exe", 'Hemoglobin'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', 'Chrome_WidgetWin_1'))) {
    "=== $($b[0]) $(if ($b[0] -eq 'ours') { & $b[1] --version } else { (Get-Item $b[1]).VersionInfo.ProductVersion })"
    $page = "http://127.0.0.1:8765/pens.html?$($b[0])"
    Start-Process $b[1] $(if ($b[0] -eq 'ours') { $page } else { "--user-data-dir=$env:TEMP\pens --no-first-run --no-default-browser-check --window-position=0,0 --window-size=960,740 $page" }); Start-Sleep 7
    $w = [L]::FindWindowW($b[2], [NullString]::Value); [L]::MoveWindow($w, 0, 0, 960, 740, $true) | Out-Null; [L]::Front($w); hands wait 500
    $r = [Hands]::Place(); $script:o = @(($r.X + 1), ($r.Y + $(if ($b[0] -eq 'ours') { 81 } else { 86 })))
    said 'it is there' | Out-Null
    hands move 300 250 wait 200 click 300 250; said 'a mouse'
    pen near 100 120 tilt 30 -20 go 200 160 0; said 'near'
    pen down 60 120 200 wait 1500 up wait 300; said 'pressed and held for 1.5 s'
    pen down 60 160 100 go 300 160 900 go 460 260 300 up wait 200; said 'a line'; shot "$($b[0])-line"
    pen near 100 200 down 100 200 300 up wait 60 down 101 201 300 up wait 300; said 'twice'
    pen barrel 1 near 200 220 down 200 220 300 up barrel 0 wait 300; said 'with the button at its side'
    # Nobody can turn a pen around while it is near.
    pen away rest 500 rubber 1 near 60 160 wait 60 down 60 160 500 go 300 160 500 up wait 100 away rest 500 rubber 0; said 'its rubber'; shot "$($b[0])-rubber"
    pen near 30 424 down 30 424 300 go 200 424 300 up wait 300; hands key f8 wait 200; said 'over text'
    pen near 600 90 down 600 90 300 go 640 200 300 go 650 300 300 wait 300 up wait 500; said 'drags something in the page'; shot "$($b[0])-dragged"
    pen near 575 424 down 575 424 300 up wait 500 away; said 'a link'
    if ($b[0] -eq 'ours') {
        [L]::MoveWindow($w, 40, 60, 900, 600, $true) | Out-Null; hands wait 600; $r = [Hands]::Place(); $script:o = @(($r.X + 1), ($r.Y + 81))
        pen near 400 -65 down 400 -65 300 go 430 -45 300 go 460 -25 300 up wait 500 away; $after = [Hands]::Place(); "--- the window by its title: from $($r.X) $($r.Y) to $($after.X) $($after.Y), 60 40 is right"
        $script:o = @(($after.X + 1), ($after.Y + 81)); pen near 827 -23 down 827 -23 300 up wait 900 away; hands wait 300; "--- a new tab by its button: $([Hands]::Title())"; shot 'tab'
        pen near 60 -65 down 60 -65 300 up wait 600 away; "--- the first tab again: $([Hands]::Title())"
        pen near 60 -65 down 60 -65 300 go 200 20 300 go 260 200 300 wait 500 up wait 1500 away; "--- a tab dragged out: $(@(Get-Process hemo -ErrorAction SilentlyContinue | Where-Object MainWindowTitle).Count) processes with windows, in front $([Hands]::Title()) at $([Hands]::Place())"; shot 'torn'; hands key alt+f4 wait 900
        $r = [Hands]::Place(); "--- the window that stays: $([Hands]::Title())"; $script:o = @(($r.X + 1), ($r.Y + 81)); pen near 769 -63 down 769 -63 300 up wait 900 away; shot 'after-button'; "--- put away by its button: $([Hands]::Title())"
    }
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
}
Stop-Process $server -Force; exit 0
