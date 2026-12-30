# Issue #48: `bound(.., 0)` of ours sets TCP_MAXRT to 0 on Windows. Is that what a new socket says by itself, or "no time at all"? And does an answer go on that was cut off in its middle for 5, 12 and 20 s, while something of ours waits to be acknowledged: with the option as it is, set to 0, to 15 and back to 0, to 6 and back to 0, and left at 15?
$env:ONLY = 'second'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; Add-Type -Path .github\probe\rt.cs; "$((Get-CimInstance Win32_OperatingSystem).Caption)"; [Rt]::Fresh()
python -m pip install -q pydivert 2>&1 | Select-Object -Last 1
$ways = if ("$env:ONLY" -match 'second') { @('as it is', @()), @('15, then -1', @(15, -1)), @('15, then 21', @(15, 21)), @('15, then 30', @(15, 30)), @('15, then 60', @(15, 60)), @('left at 6', @(6)) } else { @('as it is', @()), @('set to 0', @(0)), @('15, then 0', @(15, 0)), @('6, then 0', @(6, 0)), @('left at 15', @(15)) }; $cuts = if ("$env:ONLY" -match 'second') { 12, 20, 40 } else { 5, 12, 20 }
foreach ($cut in $cuts) { foreach ($way in $ways) {
  $port = [Rt]::Begin([int[]]$way[1]); $f = "$PWD\out\s.txt"; Remove-Item $f -ErrorAction SilentlyContinue; $w = Start-Process python "-u .github\probe\swallow.py $port" -PassThru -WindowStyle Hidden -RedirectStandardOutput $f -RedirectStandardError "$PWD\out\e.txt"; foreach ($k in 1..80) { if ((Get-Content $f -ErrorAction SilentlyContinue) -match 'swallows') { break }; Start-Sleep -Milliseconds 100 }
  [Rt]::Cut(); Start-Sleep $cut; Stop-Process $w -Force; $said = [Rt]::End(70000); $l = @(Get-Content $f -ErrorAction SilentlyContinue); "  cut off for {0,2} s, {1,-11}: {2}  (swallowed {3})" -f $cut, $way[0], $said, ($l.Count - 1); Get-Content out\e.txt -ErrorAction SilentlyContinue | Select-Object -Last 1; Start-Sleep 1 } }
exit 0
