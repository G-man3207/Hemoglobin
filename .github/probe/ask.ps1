# The clock of the computer jumps while ours and Edge are open, as on computers that also run Linux, or after a day in a bag: do timers, pictures, films and workers go on, and do pages see the new time? And do new pages open with it?
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Z { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
[Hands]::Sharp(); $log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [Z]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
Stop-Service w32time -ErrorAction SilentlyContinue; Get-Service vmictimesync -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name): $($_.Status)"; Stop-Service $_ -Force -ErrorAction SilentlyContinue }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$watch = [Diagnostics.Stopwatch]::StartNew(); $real = Get-Date
Start-Process $edge "--user-data-dir=$env:TEMP\settime --no-first-run --no-default-browser-check --window-position=0,0 --window-size=520,700 http://127.0.0.1:8765/settime.html?who=edge"; Start-Sleep 6; Start-Process .\hemo.exe 'http://127.0.0.1:8765/settime.html?who=ours'; Start-Sleep 8; [Z]::Hide()
function mark($t) { Add-Content $log "### ---- $t; the computer says $((Get-Date).ToString('dd HH:mm:ss'))" -Encoding utf8 }
mark 'before'; Start-Sleep 5
foreach ($by in @('one hour back', -3600), @('three hours on', 10800), @('two days back', -172800), @('forty days on', 3456000)) { Set-Date -Adjust ([TimeSpan]::FromSeconds($by[1])) | Out-Null; mark $by[0]; Start-Sleep 9
    & .\hemo.exe --session "s$($by[1])" --once open http://127.0.0.1:8765/settime.html?who=new then eval 'document.title + " " + new Date().toISOString()' 2>&1 | ForEach-Object { "  $($by[0]), a page without a window: $_" } }
[Hands]::Shot("$PWD\out\1.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Set-Date ($real + $watch.Elapsed) | Out-Null; Start-Service w32time -ErrorAction SilentlyContinue
Get-Content $log | Where-Object { $_ -match '^### (edge|ours|----)' }; Stop-Process $server -Force; exit 0
