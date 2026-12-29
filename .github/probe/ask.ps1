# A page whose pictures take W beats of the screen: how many a second does it make, with the old build (old/), the new one (next/) and Edge, on screens that pretend (Windows 2022)?
$env:ONLY = 'x 1280x720@280,1920x1080@144 whole,script'
# ONLY='x 1280x720@60,1280x720@280', behind that the modes of the page if not all: 'x 1280x720@280 script'. The page is tools/smooth/beats.html, which counts its own, and with 'whole' all of the window changes each time. A new picture every max(1, W) beats is the most there is.
$rates = (($env:ONLY -split ' ')[1] -split ',' | ForEach-Object { "<g_refresh_rate>$(($_ -split '@')[1])</g_refresh_rate>" } | Sort-Object -Unique) -join ''
$s = (Get-Content .github\probe\roll.ps1 -Raw).Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual')
Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {')); $sizes = @($sizes | Where-Object { $_ -match '^\d' }); $modes = ($env:ONLY -split ' ')[2]; $modes = if ($modes) { $modes -split ',' } else { 'script', 'whole' }
$log = "$PWD\out\late.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }; "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3; "a beat of the compositor: $([Math]::Round([Roll]::Beat(), 2)) ms"
  foreach ($mode in $modes) { foreach ($x in 'one', 'two', 'Edge') { $page = "http://127.0.0.1:8765/beats.html?hz=$rate&mode=$mode&t=2000&w=$(if ($env:W) { $env:W } else { '0.3,0.9,1.2,1.4,1.6,2.2' })"; $from = (Get-Content $log).Count
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\late-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', $page; Start-Sleep 5; $w = [Roll]::Find('Chrome_WidgetWin_1') }
    else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\late-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 5; $w = [Roll]::Find('Hemoglobin') }
    foreach ($i in 1..90) { if ((Get-Content $log | Select-Object -Skip $from) -match '"end":1') { break }; Start-Sleep -Milliseconds 500 }
    $said = foreach ($l in Get-Content $log | Select-Object -Skip $from | Where-Object { $_ -match '^\{' }) { $o = $l | ConvertFrom-Json; if ($o.end) { "($($o.seen) $($o.size))" } else { $beat = 1000 / [double]$rate; $by = $o.gaps | Group-Object { [Math]::Round($_ / $beat) } | Sort-Object { [int]$_.Name } | ForEach-Object { "$($_.Name)x$($_.Count)" }; "w $($o.w): $([Math]::Round($o.n * 1000 / $o.ms)) [$(($by | Select-Object -First 5) -join ' ')]" } }
    "$x, $mode`: $($said -join '; ')"; [Hands]::Shot("$PWD\out\$x-$mode-$rate.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
}
Stop-Process $server -Force; exit 0
