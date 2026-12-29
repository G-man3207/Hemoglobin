# Does something that moves stand still while the page gives memory back? The build of old/ (if one is given), that of next/, and Edge: stall.html for a minute each, twice.
mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class W { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [W]::Hide()
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "is-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "is-$x" hemo.exe; "$x is $(& ".\is-$x\hemo.exe" --version)" } }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $k = 0
foreach ($n in $(if ($env:ONLY) { $env:ONLY -split ',' } else { '0.3', '1.5' })) { foreach ($who in 'old', 'next', 'edge', 'next', 'old') { $k++; $name = "$who$k-$n"; $url = "http://127.0.0.1:8765/stall.html?n=$n&who=$name"
  if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\stall --no-first-run --no-default-browser-check $url" } elseif (Test-Path "is-$who") { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\stall-$k"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\is-$who\hemo.exe" $url; $env:LOCALAPPDATA = $was } else { continue }
  Start-Sleep 4; [W]::Hide(); foreach ($i in 1..120) { Start-Sleep 1; if ((Get-Content $log) -match "### /?$name`: done") { break } }
  Get-Process hemo, msedge -ErrorAction SilentlyContinue | ForEach-Object { if ($_.WorkingSet64 -gt 150MB) { "  $name, a process with $([int]($_.WorkingSet64 / 1MB)) MB in memory" } }
  Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; Get-Content $log | Where-Object { $_ -match "^### /?$name" } } }
Stop-Process $server -Force; exit 0
