# What a window costs when nobody touches it, as tools/rest/run.py on Linux: SCENES='quiet spinner minimize:spinner ...', ours (next/) and Chrome in turns, after WARM seconds for TAKE seconds.
param([string]$Scenes = 'quiet spinner', [int]$Warm = 120, [int]$Take = 60, [string]$Who = 'ours Chrome')
mkdir out, site -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\count.cs -ReferencedAssemblies System.Core
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out int p);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  public static IntPtr Find(string kind, bool exact) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
  public static string Title(IntPtr w) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); return n.ToString(); }
}
"@
[Hands]::Sharp(); Copy-Item .github\probe\rest.html site\rest.html
@'
import http.server
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8123), lambda *a: H(*a, directory='site')).serve_forever()
'@ | Set-Content site\serve.py -Encoding ascii
$server = Start-Process python site\serve.py -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; $url = 'http://127.0.0.1:8123/rest.html?'
"--- ours $(if ($zip) { .\hemo.exe --version }), Chrome $((Get-Item $chrome).VersionInfo.ProductVersion), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS; $Warm s of rest, then $Take s"
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$role = [Func[int, string]] { param($id) $l = (Get-CimInstance Win32_Process -Filter "ProcessId=$id").CommandLine; if ($l -match '--type=([a-z-]+)') { if ($l -match 'utility-sub-type=(\w+)') { $Matches[1] } else { $Matches[1] } } elseif ($l -match '--(page|user32)') { $Matches[1] } else { 'browser' } }
$both = $Who -split ' '
foreach ($scene in $Scenes -split ' ') { foreach ($who in $both) {
    if ($who -eq 'ours' -and -not $zip) { continue }
    $mode, $kind = if ($scene -match ':') { $scene -split ':' } else { '', $scene }
    $urls = if ($kind -eq 'empty') { @() } elseif ($kind -eq 'twenty') { @("${url}quiet&vis") + @(0..4 | ForEach-Object { $i = $_; 'news', 'mail', 'shop', 'chat' | ForEach-Object { "$url$_&$i" } }) } else { @("$url$kind&vis") }
    $dir = "$env:TEMP\rest-$(Get-Random)"; $env:LOCALAPPDATA_WAS = $env:LOCALAPPDATA
    if ($who -eq 'ours') { $env:LOCALAPPDATA = $dir; mkdir $dir | Out-Null; $p = if ($urls) { Start-Process .\hemo.exe $urls -PassThru -NoNewWindow } else { Start-Process .\hemo.exe '--window' -PassThru -NoNewWindow }; $env:LOCALAPPDATA = $env:LOCALAPPDATA_WAS; $class = 'Hemoglobin' }
    else { $p = Start-Process $chrome (@("--user-data-dir=$dir", '--no-first-run', '--no-default-browser-check', '--window-position=20,20', '--window-size=980,680') + $urls) -PassThru; $class = 'Chrome_WidgetWin_1' }
    $w = [IntPtr]::Zero; foreach ($i in 1..100) { $w = [W]::Find($class, $true); if ($w -ne [IntPtr]::Zero) { break }; Start-Sleep -Milliseconds 100 }
    Start-Sleep 3; [W]::MoveWindow($w, 20, 20, 980, 680, $true) | Out-Null; [W]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1
    if ($kind -eq 'twenty') { hands key ctrl+1 wait 1000 }
    if ($mode -eq 'behind') { hands key ctrl+t wait 800 type "${url}quiet" key enter wait 2000 }
    # The mouse lies where nothing of the window hears it.
    [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point 1015, 760
    $cover = $null
    if ($mode -eq 'minimize') { [W]::ShowWindow($w, 6) | Out-Null }
    if ($mode -eq 'cover') { $cover = Start-Process notepad -PassThru; Start-Sleep 3; $n = [W]::Find('Notepad', $true); [W]::ShowWindow($n, 3) | Out-Null; [W]::SetForegroundWindow($n) | Out-Null }
    Start-Sleep $Warm; $before = [W]::Title($w); [Hands]::Shot("$PWD\out\$($scene -replace ':', '-')-$who.png")
    $said = [Count]::Of($p.Id, $Take, $role); "$($scene.PadRight(17)) $($who.PadRight(6)) $said; title '$before' -> '$([W]::Title($w))'"
    if ($mode -match 'minimize|cover') { if ($cover) { Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process -Force } else { [W]::ShowWindow($w, 9) | Out-Null }; Start-Sleep 2; "    back: '$([W]::Title($w))'" }
    Get-Process hemo, chrome, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
} }
Stop-Process $server -Force
exit 0
