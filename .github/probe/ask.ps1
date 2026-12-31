# HOW LATE A SHORT TIMER OF A PAGE COMES AFTER A MOMENT OF REST (issue 41, 30 December 2026): 1, 5 and 16 ms after 100 ms of nothing, 120 times each, for versions as they were published, the build in next/ and Edge.
$env:ONLY = '0.7.5,next,next-arm,Edge 2'
# ONLY='0.6.7,0.7.3,0.7.4,0.7.4-arm,next,Edge 2' ON=windows-11-arm: "-arm" is the one made for that processor; the number says how many rounds; 'film41' after it: how even a film of 60 pictures a second goes. Windows Server doesn't show what Windows 11 does: see probe-ticks41.
$names, $rounds, $which = $env:ONLY -split ' '; if (-not $which) { $which = 'waits41' }; $names = $names -split ','; $rounds = if ($rounds) { [int]$rounds } else { 1 }; $ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Windows.Forms; $asks = @(Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue); if ($asks) { $asks | Stop-Process -Force; Start-Sleep 4; [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep 1 }
mkdir out -Force | Out-Null; $log = "$PWD\out\waits41.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in $names) { mkdir "p-$x" -Force | Out-Null; if ($x -match '^\d') { $cpu = if ($x -match '-arm$') { 'aarch64' } else { 'x86_64' }; Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/download/v$($x -replace '-arm')/hemoglobin-windows-$cpu.zip" -OutFile "p-$x.zip" -UseBasicParsing; & "$env:SystemRoot\System32\tar.exe" -xf "p-$x.zip" -C "p-$x" }
  elseif ($x -match '^next') { $cpu = if ($x -match '-arm$') { 'aarch64' } else { 'x86_64' }; $zip = Get-ChildItem next -Recurse -Filter "hemoglobin-windows-$cpu.zip" | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" } }
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
foreach ($k in 1..$rounds) { "=== round $k"; $order = if ($k % 2) { $names } else { $names[($names.Count - 1)..0] }
  foreach ($x in $order) { $from = @(Get-Content $log).Count; $page = "http://127.0.0.1:8765/$which.html"
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\w41-edge", '--no-first-run', '--no-default-browser-check', $page }
    else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\w41-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\p-$x\hemo.exe" $page; $env:LOCALAPPDATA = $was }
    foreach ($i in 1..180) { if (@(Get-Content $log | Select-Object -Skip $from | Where-Object { $_ -match '"late"' })) { break }; Start-Sleep -Milliseconds 500 }
    $o = Get-Content $log | Select-Object -Skip $from | Where-Object { $_ -match '^\{.*"late"' } | Select-Object -Last 1; "  $($x.PadRight(10)) $(if ($o) { ($o | ConvertFrom-Json).late } else { 'said nothing' })"
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
Stop-Process $server -Force; exit 0
