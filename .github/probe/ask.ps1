# From which waiting time on do timers of a page come late, since the clock of Windows ticks 64 times a second again? Edge and ours.
mkdir out -Force | Out-Null; $log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; "$((Get-CimInstance Win32_OperatingSystem).Caption)"
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
foreach ($who in 'edge', 'ours') { if ($who -eq 'edge') { Start-Process "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" "--user-data-dir=$env:TEMP\ticks --no-first-run --no-default-browser-check http://127.0.0.1:8765/ticks.html?edge" } elseif ($zip) { Start-Process .\hemo.exe 'http://127.0.0.1:8765/ticks.html?ours' } else { continue }
  foreach ($i in 1..120) { Start-Sleep 1; if (Get-Content $log | Where-Object { $_ -match "said\?$who" }) { break } }; Get-Process msedge, hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
Get-Content $log -Encoding utf8; Stop-Process $server -Force; exit 0
