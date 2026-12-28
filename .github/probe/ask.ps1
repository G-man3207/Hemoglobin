# Habits of Windows, in Chrome, Edge and ours (next/): how far words go for the caret and for a double click, copying with Insert, and scrolling by a press of the wheel.
$env:ONLY = 'ours'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class L {
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  public static void Front(IntPtr w) { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } keybd_event(0x12, 0, 0, IntPtr.Zero); ShowWindow(w, 9); SetForegroundWindow(w); keybd_event(0x12, 0, 2, IntPtr.Zero); System.Threading.Thread.Sleep(600); }
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr m);
  public static void Go(int x, int y) { SetCursorPos(x, y); mouse_event(1, 1, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(15); mouse_event(1, -1, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(15); } public static void Button(uint f) { mouse_event(f, 0, 0, 0, IntPtr.Zero); System.Threading.Thread.Sleep(30); }
}
"@
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 150; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ -and $_ -notmatch '^###' }); $o = $all | Select-Object -Skip $from; $script:from = $all.Count; $o }
function state($what) { hands key f8 wait 120; "  ${what}: $((said) -join ' ')" }
function went($what) { hands key f9 wait 200; $l = (said) -join ' '; $a = @(); try { $a = $l | ConvertFrom-Json } catch { }; "  ${what}: $($a.Count) steps: $l" }
function at($x, $y) { [L]::Go($script:o[0] + $x, $script:o[1] + $y) }
$browsers = @(@('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe', 'Chrome_WidgetWin_1'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', 'Chrome_WidgetWin_1'))
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; $browsers += , @('ours', "$PWD\hemo.exe", 'Hemoglobin') }
if ($env:ONLY) { $browsers = @($browsers | Where-Object { $_[0] -match $env:ONLY }) }
foreach ($b in $browsers) {
    "=== $($b[0]) $(if ($b[0] -eq 'ours') { & $b[1] --version } else { (Get-Item $b[1]).VersionInfo.ProductVersion })"
    $page = "http://127.0.0.1:8765/habits.html?$($b[0])"
    Start-Process $b[1] $(if ($b[0] -eq 'ours') { $page } else { "--user-data-dir=$env:TEMP\habits-$($b[0]) --no-first-run --no-default-browser-check --window-position=20,10 --window-size=960,700 $page" }); Start-Sleep 7; [L]::Front([L]::FindWindowW($b[2], [NullString]::Value))
    $there = (said) | Select-Object -Last 1 | ConvertFrom-Json; if ($b[0] -eq 'ours') { $r = [Hands]::Place(); $script:o = @(($r.X + 1), ($r.Y + 81)) } else { $script:o = @([int]$there.x, [int]$there.y) }; "  the page is at $($script:o -join ','), $($there.view -join 'x')"
    at 700 60; [L]::Button(2); [L]::Button(4); Start-Sleep -Milliseconds 400
    '--- words'
    foreach ($f in @('textarea', 'f2'), @('editor', 'f4')) {
        hands key f7 key $f[1]; foreach ($i in 1..4) { hands key ctrl+right; state "$($f[0]), Ctrl+Right $i" }; hands key ctrl+left; state 'Ctrl+Left'; hands key ctrl+left; state 'Ctrl+Left again'
        hands key f7 key $f[1] key ctrl+shift+right; state 'Ctrl+Shift+Right'; hands key ctrl+shift+right; state 'once more'; hands key f7 key $f[1] key ctrl+delete; state 'Ctrl+Delete'; hands key ctrl+delete; state 'once more'; hands key end key ctrl+backspace; state 'End, Ctrl+Backspace'
    }
    '--- a double click'
    hands key f7; at 75 172; [L]::Button(2); [L]::Button(4); [L]::Button(2); [L]::Button(4); state 'on "beta"'; Start-Sleep -Milliseconds 600; at 130 172; [L]::Button(2); [L]::Button(4); [L]::Button(2); [L]::Button(4); state 'on "gamma."'; Start-Sleep -Milliseconds 600
    at 22 172; [L]::Button(2); [L]::Button(4); [L]::Button(2); at 80 172; at 82 172; [L]::Button(4); state 'on "alpha", held and moved onto "beta"'; Start-Sleep -Milliseconds 600; at 65 32; [L]::Button(2); [L]::Button(4); [L]::Button(2); [L]::Button(4); state 'in the textarea on "two"'; Start-Sleep -Milliseconds 600; at 65 112; [L]::Button(2); [L]::Button(4); [L]::Button(2); [L]::Button(4); state 'in the editor on "two"'; Start-Sleep -Milliseconds 600
    '--- Insert'
    hands key f7 key f2 key shift+end key ctrl+insert key end key shift+insert; state 'Ctrl+Insert, Shift+Insert'; hands key f7 key f2 key ctrl+shift+right key shift+delete; state 'Shift+Delete'; hands key shift+insert; state 'and back'
    '--- the wheel pressed once'
    hands key f7; at 700 300; [L]::Button(0x20); [L]::Button(0x40); Start-Sleep -Milliseconds 300; shot "$($b[0])-wheel"
    foreach ($d in 10, 20, 40, 80, 160, 300) { at 700 (300 + $d); hands wait 200 key f13 wait 800; if ($d -eq 80) { shot "$($b[0])-wheel-down" }; "  ${d} below: " }
    at 700 200; Start-Sleep -Milliseconds 700; shot "$($b[0])-wheel-up"; [L]::Button(2); [L]::Button(4); Start-Sleep -Milliseconds 200; went 'all of it'; at 700 400; Start-Sleep -Milliseconds 500; went 'after a click'; state 'heard'
    foreach ($d in 20, 40, 80, 160, 300) { hands key f7; at 700 300; [L]::Button(0x20); [L]::Button(0x40); at 700 (300 + $d); Start-Sleep -Milliseconds 1500; [L]::Button(2); [L]::Button(4); Start-Sleep -Milliseconds 100; went "$d below for 1.5 s" }
    '--- held and moved'
    hands key f7; at 700 300; [L]::Button(0x20); at 700 340; at 700 400; Start-Sleep -Milliseconds 800; [L]::Button(0x40); Start-Sleep -Milliseconds 100; went 'held, 100 below'; at 700 500; Start-Sleep -Milliseconds 500; went 'after it was let go'; state 'heard'
    '--- in a box, on a link, with a key'
    hands key f7; at 100 280; [L]::Button(0x20); [L]::Button(0x40); at 200 380; Start-Sleep -Milliseconds 800; shot "$($b[0])-box"; hands key escape wait 100; went 'a box, 100 to the right and below'; at 300 480; Start-Sleep -Milliseconds 400; went 'after Escape'
    hands key f7; at 60 212; [L]::Button(0x20); [L]::Button(0x40); at 60 312; Start-Sleep -Milliseconds 800; state 'a link'; went 'a link'; "  $((said) -join ' ')"
    if ($b[0] -eq 'ours') { Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force } else { Get-Process chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force }; Start-Sleep 1
}
Stop-Process $server -Force
exit 0
