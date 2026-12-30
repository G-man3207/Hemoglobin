# Where the milliseconds go between a key (a click, a turn of the wheel) and the changed pixels: every hop from thread to thread, by the switches of threads that xperf notes, for the build in old/ (one), in next/ (two) and Edge.
$env:ONLY = 'x 1920x1080@280 tab ?tab=a'
# ONLY='x 1920x1080@280 key,wheel ?long': the screens, which pretend (Windows 2022), what is done, and the page (?long, ?rich, ?work). felt.c does it and says when it was seen; hops.py puts the hops of all times over each other.
$s = Get-Content .github\probe\roll.ps1 -Raw; $rates = (($env:ONLY -split ' ')[1] -split ',' | ForEach-Object { "<g_refresh_rate>$(($_ -split '@')[1])</g_refresh_rate>" } | Sort-Object -Unique) -join ''
$s = $s.Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual'); Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$whats = "$(($env:ONLY -split ' ')[2])"; $whats = if ($whats) { $whats -split ',' } else { 'key', 'wheel' }; $sizes = ($env:ONLY -split ' ')[1] -split ','
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\felt.c /Fefelt.exe" | Select-String 'error|warning'
$log = "$PWD\out\felt.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; (Get-Process -Id $PID).PriorityClass = 'High'
$xperf = 'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\xperf.exe'; $places = @{ key = 40, 100, 160; click = 40, 700, 160; wheel = 20, 500, 600; tab = 20, 500, 600 }
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }; "=== $size`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3
  foreach ($x in 'one', 'two', 'Edge') { $page = @("http://127.0.0.1:8765/felt.html$(($env:ONLY -split ' ')[3])"); if ($page[0] -match 'tab=a') { $page += $page[0] -replace 'tab=a', 'tab=b' }
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' (@("--user-data-dir=$env:TEMP\felt-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized') + $page); Start-Sleep 9; $w = [Roll]::Find('Chrome_WidgetWin_1'); $program = 'msedge.exe' }
    else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\felt-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 6; [Hands]::Restore(); $w = [Roll]::Find('Hemoglobin'); $program = 'hemo.exe' }
    $null = [Roll]::ShowWindow($w, 3); Start-Sleep 3; [Hands]::Shot("$PWD\out\$x-$rate.png")
    foreach ($what in $whats) { $n, $px, $py = $places[$what]
      "$x, without a trace: $(& .\felt.exe $what $n $px $py)"
      & $xperf -on PROC_THREAD+LOADER+CSWITCH+DISPATCHER -BufferSize 1024 -MinBuffers 64 -MaxBuffers 640 -f "$env:TEMP\k.etl" 2>&1 | Out-Null
      "$x, with one:        $(& .\felt.exe $what $n $px $py "$env:TEMP\each.txt")"
      $roles = @{}; foreach ($p in Get-CimInstance Win32_Process -Filter "Name='$program' OR Name='dwm.exe' OR Name='csrss.exe'") { $roles["$($p.ProcessId)"] = if ($p.Name -ne $program) { $p.Name -replace '\.exe' } elseif ($p.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } elseif ($p.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' } }
      & $xperf -d "$env:TEMP\h.etl" 2>&1 | Out-Null; $roles.GetEnumerator() | ForEach-Object { "$($_.Key) $($_.Value)" } | Set-Content "out\$x-$what.roles" -Encoding ascii
      & $xperf -i "$env:TEMP\h.etl" -o "$env:TEMP\h.csv" -a dumper 2>&1 | Select-Object -Last 1
      python .github\probe\hops.py "$env:TEMP\h.csv" "out\$x-$what.roles" "$env:TEMP\each.txt" "out\$x-$what-$rate.hops"; Remove-Item "$env:TEMP\*.etl", "$env:TEMP\h.csv" -ErrorAction SilentlyContinue }
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
}
Stop-Process $server -Force; exit 0
