# ISSUE 41'S OWN PAGE, PICTURE BY PICTURE: which thread of which process runs when, for versions as they were published, next/ and Edge, by the switches of threads that xperf notes (line.py of probe-line).
$env:ONLY = '0.6.7,0.7.3,0.7.4,Edge 2560x1440@280'
# ONLY='0.6.7,0.7.3,0.7.4,next,Edge 2560x1440@280'
$names, $size = $env:ONLY -split ' '; $names = $names -split ','; $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }
$rates = "<g_refresh_rate>$rate</g_refresh_rate>"
$s = (Get-Content .github\probe\roll.ps1 -Raw).Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual')
Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {')); $ProgressPreference = 'SilentlyContinue'; $part, $rate = "$(($env:ONLY -split ' ')[1])" -split '@'
$log = "$PWD\out\line41.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$xperf = 'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\xperf.exe'
foreach ($x in $names) { if ($x -match '^\d') { mkdir "p-$x" -Force | Out-Null; Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/download/v$x/hemoglobin-windows-x86_64.zip" -OutFile "p-$x.zip" -UseBasicParsing; & "$env:SystemRoot\System32\tar.exe" -xf "p-$x.zip" -C "p-$x" } elseif ($x -ne 'Edge') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" } }
pretended; "=== $part@$rate`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3
foreach ($x in $names) { $page = 'http://127.0.0.1:8765/beat41.html'
  if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\line-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', $page; $program = 'msedge.exe'; $kind = 'Chrome_WidgetWin_1' }
  else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\line-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\p-$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; $program = 'hemo.exe'; $kind = 'Hemoglobin' }
  Start-Sleep 4; $null = [Roll]::ShowWindow([Roll]::Find($kind), 3); Start-Sleep 4
  & $xperf -on PROC_THREAD+LOADER+CSWITCH+DISPATCHER -BufferSize 1024 -MinBuffers 64 -MaxBuffers 320 -f "$env:TEMP\k.etl" 2>&1 | Out-Null; Start-Sleep 1; & $xperf -d "$env:TEMP\$x.etl" 2>&1 | Out-Null
  $roles = @{}; foreach ($p in Get-CimInstance Win32_Process -Filter "Name='$program' OR Name='dwm.exe'") { $roles["$($p.ProcessId)"] = if ($p.Name -ne $program) { 'dwm' } elseif ($p.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } elseif ($p.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' } }
  Start-Sleep 7; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force
  $roles.GetEnumerator() | ForEach-Object { "$($_.Key) $($_.Value)" } | Set-Content "out\$x-$rate.roles" -Encoding ascii
  & $xperf -i "$env:TEMP\$x.etl" -o "$env:TEMP\$x.csv" -a dumper 2>&1 | Select-Object -Last 1; "--- $x"
  python .github\probe\line.py "$env:TEMP\$x.csv" "out\$x-$rate.roles" "out\$x-$rate.line"; "the page itself: $(Get-Content $log | Where-Object { $_ -match '^\{.*"all"' } | Select-Object -Last 1)"
  Remove-Item "$env:TEMP\$x.etl", "$env:TEMP\$x.csv" -ErrorAction SilentlyContinue }
Stop-Process $server -Force; exit 0
