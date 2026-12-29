# Which thread of which process runs when, picture by picture, while a page works: ours in next/ (and old/, and Edge with 'Edge' behind it), by the switches of threads that xperf notes. The page is beats.html of probe-late.
$env:ONLY = 'mode=whole&w=1.4 1920x1080@280,1920x1080@60'
# ONLY='mode=whole&w=1.4 1920x1080@280,1920x1080@60': its query, and the screens, which pretend (Windows 2022).
$rates = (($env:ONLY -split ' ')[1] -split ',' | ForEach-Object { "<g_refresh_rate>$(($_ -split '@')[1])</g_refresh_rate>" } | Sort-Object -Unique) -join ''
$s = (Get-Content .github\probe\roll.ps1 -Raw).Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual')
Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$log = "$PWD\out\line.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$xperf = 'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\xperf.exe'
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }; "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3
  foreach ($x in @('one', 'two') + $(if ($env:ONLY -match 'Edge') { 'Edge' })) { $page = "http://127.0.0.1:8765/beats.html?hz=$rate&t=14000&$url"
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\line-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', "`"$page`""; $program = 'msedge.exe'; $kind = 'Chrome_WidgetWin_1' }
    else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\line-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" "`"$page`""; $env:LOCALAPPDATA = $was; $program = 'hemo.exe'; $kind = 'Hemoglobin' }
    Start-Sleep 4; $null = [Roll]::ShowWindow([Roll]::Find($kind), 3); Start-Sleep 5
    & $xperf -on PROC_THREAD+LOADER+CSWITCH+DISPATCHER -BufferSize 1024 -MinBuffers 64 -MaxBuffers 320 -f "$env:TEMP\k.etl" 2>&1 | Out-Null; Start-Sleep 1; & $xperf -d "$env:TEMP\$x.etl" 2>&1 | Out-Null; [Hands]::Shot("$PWD\out\$x-$rate.png")
    $roles = @{}; foreach ($p in Get-CimInstance Win32_Process -Filter "Name='$program' OR Name='dwm.exe'") { $roles["$($p.ProcessId)"] = if ($p.Name -ne $program) { 'dwm' } elseif ($p.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } elseif ($p.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' } }
    Start-Sleep 9; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force
    $roles.GetEnumerator() | ForEach-Object { "$($_.Key) $($_.Value)" } | Set-Content "out\$x-$rate.roles" -Encoding ascii
    & $xperf -i "$env:TEMP\$x.etl" -o "$env:TEMP\$x.csv" -a dumper 2>&1 | Select-Object -Last 1; "--- $x"
    python .github\probe\line.py "$env:TEMP\$x.csv" "out\$x-$rate.roles" "out\$x-$rate.line"; $l = Get-Content $log | Where-Object { $_ -match '^\{"mode"' } | Select-Object -Last 1 | ConvertFrom-Json; "the page itself: $([Math]::Round($l.n * 1000 / $l.ms)) pictures a second"
    Remove-Item "$env:TEMP\$x.etl", "$env:TEMP\$x.csv" -ErrorAction SilentlyContinue } }
Stop-Process $server -Force; exit 0
