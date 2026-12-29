# Whether intervals keep their rhythm, in front and behind another tab: ours beside Edge.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class W { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [W]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($who in 'ours', 'edge') { $url = "http://127.0.0.1:8765/rhythm.html?who=$who"; if ($who -eq 'ours') { if (-not (Test-Path hemo.exe)) { continue }; Start-Process .\hemo.exe $url } else { Start-Process $edge "--user-data-dir=$env:TEMP\rhythm --no-first-run --no-default-browser-check $url" }; Start-Sleep 4; [W]::Hide()
  foreach ($i in 1..60) { Start-Sleep 1; if ((Get-Content $log) -match "### $who`: ready") { break } }; hands key ctrl+t wait 500; foreach ($i in 1..110) { Start-Sleep 1; if ((Get-Content $log) -match "### $who`: done") { break } }
  Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
Get-Content $log | Where-Object { $_ -match '^### (ours|edge)' }; Stop-Process $server -Force; exit 0
