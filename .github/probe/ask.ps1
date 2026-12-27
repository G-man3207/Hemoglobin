# Windows that nobody sees: which events tell of it, how many of them come while somebody works in another program, and what lies above a window then.
mkdir out, site -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\sees.cs -ReferencedAssemblies System.Windows.Forms, System.Core
[Hands]::Sharp()
'<!doctype html><meta charset=utf-8><title>x</title><style>@keyframes s{to{transform:rotate(360deg)}}div{width:200px;height:200px;border:20px solid #cdf;border-left-color:navy;animation:s 1s linear infinite}</style><div></div><script>
let changes = 0, frames = 0, log = []; const from = Date.now(), say = t => { log.push(t); fetch("/say?" + encodeURIComponent(t)) }
document.onvisibilitychange = () => say(document.visibilityState + " " + ++changes + " frames " + frames); requestAnimationFrame(function f() { frames++; requestAnimationFrame(f) }); setInterval(() => fetch("/tick?" + document.visibilityState + "-" + frames), 1000)</script>' | Set-Content site\spin.html -Encoding ascii
@'
import http.server, sys, time, urllib.parse
class H(http.server.SimpleHTTPRequestHandler):
    def do_GET(s):
        if s.path.startswith(('/say', '/tick')):
            open(sys.argv[1], 'a').write('%.2f %s %s\n' % (time.time(), s.path[1:5].strip('?'), urllib.parse.unquote(s.path.split('?', 1)[1]))); s.send_response(204); s.end_headers()
        else: super().do_GET()
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), lambda *a: H(*a, directory='site')).serve_forever()
'@ | Set-Content site\serve.py -Encoding ascii
$said = "$PWD\out\said.txt"; '' | Set-Content $said -Encoding ascii
$server = Start-Process python "site\serve.py `"$said`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'; $chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class W {
  [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] public static extern bool PostMessageW(IntPtr w, uint m, IntPtr a, IntPtr b); [DllImport("user32")] public static extern bool LockWorkStation(); [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string k, string t);
  [DllImport("user32")] static extern uint SendInput(uint n, byte[] all, int size); [DllImport("user32")] public static extern void keybd_event(byte k, byte s, uint f, IntPtr m); [DllImport("user32")] public static extern void mouse_event(uint f, int x, int y, uint d, IntPtr m);
}
"@
function tap { foreach ($k in $args) { [W]::keybd_event($k, 0, 0, [IntPtr]::Zero) }; Start-Sleep -Milliseconds 60; foreach ($k in $args[($args.Count - 1)..0]) { [W]::keybd_event($k, 0, 2, [IntPtr]::Zero) }; Start-Sleep -Milliseconds 60 }
function now { ((Get-Date).ToUniversalTime() - [DateTime]'1970-01-01').TotalSeconds }
function since($t) { (Get-Content $said | Where-Object { $_ -and [double]($_ -split ' ')[0] -ge $t -and $_ -match ' say ' } | ForEach-Object { $x = $_ -split ' ', 3; "+$([int](([double]$x[0] - $t) * 1000)) ms $($x[2])" }) -join '; ' }
function watch($what, $act, $ms = 2500) { $t = now; [Sees]::Listen(); & $act; $heard = [Sees]::Heard2($ms); "- $what"; "    the page: $(since $t)"; $heard }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) {
    & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; $who = "$PWD\hemo.exe"; "--- the browser: $(& $who --version)"
    $b = Start-Process $who 'http://127.0.0.1:8765/spin.html' -PassThru -NoNewWindow -RedirectStandardOutput out\hemo.txt -RedirectStandardError out\hemo-errors.txt; Start-Sleep 5
    $w = [W]::FindWindowW('Hemoglobin', $null); $names = 'hemo'
} else {
    $who = $chrome; "--- the browser: $((Get-Item $who).VersionInfo.ProductVersion)"; $names = 'chrome'
    $b = Start-Process $who "--user-data-dir=$env:TEMP\seen --no-first-run --no-default-browser-check --window-position=60,40 --window-size=800,600 http://127.0.0.1:8765/spin.html" -PassThru; Start-Sleep 7
}
function cost($what, $s = 4) { $c = { (Get-Process $names -ErrorAction SilentlyContinue | Measure-Object CPU -Sum).Sum }; $x = & $c; Start-Sleep $s; "    processor time $what`: $([int](((& $c) - $x) * 1000 / $s)) ms a second" }
$n = Start-Process notepad -PassThru; Start-Sleep 3; $pad = (Get-Process notepad | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1).MainWindowHandle
"notepad: $pad"; [Sees]::All()
[W]::MoveWindow($pad, 500, 300, 400, 300, $true) | Out-Null; Start-Sleep 1
watch 'nobody does anything' { } 3000
watch 'the mouse goes over another program' { foreach ($i in 1..100) { [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point (520 + $i), (330 + $i); [W]::mouse_event(1, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 8 } } 500
watch 'somebody types there' { [W]::SetForegroundWindow($pad) | Out-Null; foreach ($i in 1..20) { tap 0x41 } } 500
cost 'beside another window'
watch 'it covers all of ours' { [W]::ShowWindow($pad, 3) | Out-Null } 3000
cost 'covered'
[Sees]::All()
watch 'the mouse goes while it is covered' { foreach ($i in 1..100) { [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point (320 + $i), (330 + $i); [W]::mouse_event(1, 0, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 8 } } 500
"    at $([Hands]::Place())"
watch 'it goes back to its size' { [W]::ShowWindow($pad, 9) | Out-Null } 2000
[W]::MoveWindow([W]::FindWindowW($(if ($zip) { 'Hemoglobin' } else { 'Chrome_WidgetWin_1' }), $null), 60, 40, 800, 600, $true) | Out-Null; Start-Sleep 1; "    now at $([Hands]::Place())"
watch 'large again' { [W]::ShowWindow($pad, 3) | Out-Null } 3000
watch 'it is put away' { [W]::ShowWindow($pad, 6) | Out-Null } 2000
watch 'and back, large' { [W]::ShowWindow($pad, 9) | Out-Null } 3000
watch 'it ends' { [W]::PostMessageW($pad, 0x10, [IntPtr]::Zero, [IntPtr]::Zero) | Out-Null; Start-Sleep 1; tap 0x4E } 2500
[Hands]::Shot("$PWD\out\1.png")
watch 'another virtual desktop (Win+Ctrl+D)' { tap 0x5B 0x11 0x44 } 4000
[Sees]::All()
[Hands]::Shot("$PWD\out\2.png"); cost 'on another desktop'
watch 'back (Win+Ctrl+Left)' { tap 0x5B 0x11 0x25 } 4000
[Sees]::All()
[Hands]::Shot("$PWD\out\3.png")
watch 'Alt+Tab, held for a second' { [W]::keybd_event(0x12, 0, 0, [IntPtr]::Zero); Start-Sleep -Milliseconds 60; tap 9; Start-Sleep 1; $script:all = [Sees]::All(); [Hands]::Shot("$PWD\out\4.png"); [W]::keybd_event(0x12, 0, 2, [IntPtr]::Zero) } 2500
"while it was held:"; $all
watch 'the desktop (Win+D)' { tap 0x5B 0x44 } 2500
watch 'and back' { tap 0x5B 0x44 } 2500
watch 'the start menu' { tap 0x5B; Start-Sleep 1; $script:all = [Sees]::All(); [Hands]::Shot("$PWD\out\5.png"); tap 0x1B } 2500
"while it was open:"; $all
$t = now; $x = Start-Process notepad -PassThru; Start-Sleep 2; $pad = (Get-Process notepad | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1).MainWindowHandle; [W]::ShowWindow($pad, 3) | Out-Null; Start-Sleep 2
"- a third program in front of the one that covers ours, which then ends without a word"
$m = Start-Process mspaint -PassThru; Start-Sleep 4; $third = (Get-Process mspaint -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | Select-Object -First 1).MainWindowHandle; if ($third) { [W]::ShowWindow($third, 9) | Out-Null; [W]::MoveWindow($third, 700, 500, 300, 200, $true) | Out-Null; [W]::SetForegroundWindow($third) | Out-Null }; Start-Sleep 2
"    before: $(since $t)"; $t = now; Get-Process notepad | Stop-Process -Force; Start-Sleep 4; "    the page: $(since $t)"; Get-Process mspaint -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
watch 'locked' { [W]::LockWorkStation() | Out-Null } 6000
cost 'locked'
if ($zip) { $w = [W]::FindWindowExW([IntPtr](-3), [IntPtr]::Zero, 'Hemoglobin orders', $null); watch 'what Windows says when the user is back (sent by this script, as nobody can type a password here)' { [W]::PostMessageW($w, 0x2B1, [IntPtr]8, [IntPtr]1) | Out-Null } 3000 }
Get-Content out\hemo.txt, out\hemo-errors.txt -ErrorAction SilentlyContinue
Get-Process hemo, chrome, msedge, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
