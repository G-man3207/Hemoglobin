# WHERE A TORN-OFF TAB GETS ITS WINDOW (for 0.9): let go over the page of its own window, beside it, on a second screen of 150 %, and from there on the first one. next/ and Chrome. The hand should be on the tab of the new window; says where it is in it, in points of that window.
$env:ONLY = 'next'
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; $s = (Get-Content .github\probe\screens.ps1 -Raw).Replace("`r", ''); Invoke-Expression $s.Substring(0, $s.IndexOf("`n`$page = "))
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir p -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C p; "$(& .\p\hemo.exe --version)"
$chrome = @("$env:ProgramFiles\Google\Chrome\Application\chrome.exe", "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1; $at = 'http://127.0.0.1:8765/torn.html'
function rows { @([S]::Windows() -split "`n" | ForEach-Object { if ($_ -match 'at (-?\d+),(-?\d+) (\d+)x(\d+) dpi (\d+): (.*)$') { [pscustomobject]@{ x = [int]$Matches[1]; y = [int]$Matches[2]; w = [int]$Matches[3]; h = [int]$Matches[4]; dpi = [int]$Matches[5]; name = $Matches[6] } } }) }
# From where (x, y, wide, high in pixels), and where the hand lets go on the screen.
$cases = @(@('over its own page', 20, 20, 800, 560, 520, 400), @('beside its window', 20, 20, 600, 380, 860, 620), @('on the second screen', 20, 20, 800, 560, 1900, 500), @('from the second to the first', 1200, 60, 1200, 800, 500, 400), @('over its own page on the second', 1200, 60, 1400, 900, 2000, 600))
foreach ($who in $(if ($env:ONLY) { $env:ONLY -split ',' } else { 'next', 'Chrome' })) { [S]::Kind = if ($who -eq 'Chrome') { 'Chrome_WidgetWin_1' } else { 'Hemoglobin' }; "=== $who"
  foreach ($c in $cases) { $name, $x, $y, $w, $h, $toX, $toY = $c; $was = $env:LOCALAPPDATA; $own = "$env:TEMP\tp-$(Get-Random)"; mkdir $own | Out-Null; if ($who -eq 'next') { $env:LOCALAPPDATA = $own }
    $exe, $how = if ($who -eq 'Chrome') { $chrome, @("--user-data-dir=$own", '--no-first-run', '--no-default-browser-check') } else { "$PWD\p\hemo.exe", @() }
    Start-Process $exe ($how + "$at`?A"); Start-Sleep 4; Start-Process $exe ($how + "$at`?B"); Start-Sleep 3; $env:LOCALAPPDATA = $was
    try { [S]::Move($x, $y, $w, $h); hands wait 300 key ctrl+1 wait 700; $r = [Hands]::Place(); $k = if ($x -ge 1024) { 1.5 } else { 1.0 }; $tab = if ($who -eq 'Chrome') { 380 } else { 320 }
      hands down ([int]($tab * $k)) ([int](18 * $k)) wait 100 drag ($toX - $r.X) ($toY - $r.Y) wait 500 up 0 0 wait 1500; $all = rows; $new = $all | Where-Object name -match '^Birch' | Select-Object -First 1; $old = $all | Where-Object name -match '^Alder' | Select-Object -First 1
      if ($new -and $old) { $g = $new.dpi / 96.0; "  $name`: let go at $toX,$toY; its window $($new.x),$($new.y) $($new.w)x$($new.h) at $([int]($g * 100)) %, the hand is at $([int](($toX - $new.x) / $g)),$([int](($toY - $new.y) / $g)) in it; the one before $($old.x),$($old.y) $($old.w)x$($old.h)" } else { "  $name`: no window of its own: $(($all | ForEach-Object name) -join ' | ')" }
      shot "$who-$($name -replace ' ', '-')" } catch { "  $name`: $_" }
    Get-Process hemo, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
