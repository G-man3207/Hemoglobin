# How many pictures of a list that scrolls and grows are torn, on screens with real beats (roll.ps1, 'x 1280x720@60,1280x720@144', or 'cost=0 1280x720@144' for a list whose scripts don't compute for 25 ms with each new row, or 'cost=0 144+60': two such screens, the windows on the second: they pretend, and only Windows 2022 can do that): each picture as the compositor made it (eye.c), and how even its steps are, beat by beat: the old build (old/), the new one (next/) and Edge.
$env:ONLY = 'cost=0&still 1280x720@60,1280x720@144'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$page = "http://127.0.0.1:8765/seams.html$(if ($url -ne 'x') { "?$url" })"
$s = (Get-Content .github\probe\seams.ps1 -Raw) -replace 'Add-Type -Path .*'; Invoke-Expression $s.Substring(0, $s.IndexOf("foreach (`$x in 'one', 'two', 'two', 'one')"))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\eye.c /Feeye.exe" | Select-String 'error|warning'
[Seams]::Eye = "$PWD\eye.exe"
$left = 0
if ($sizes -match '\+') { $left = 1280; Invoke-Expression "function pretended { $(${function:pretended}.ToString() -replace 'Set-Content C:', '$xml = $xml -replace ''<count>1</count>'', ''<count>2</count>''; Set-Content C:') }"; pretended; $both = @([regex]::Matches([Roll]::Devices(), '\\\\\.\\DISPLAY\d+(?= Virtual)') | ForEach-Object Value) }
[Seams]::Left = $left
foreach ($size in $sizes) {
  if ($left) { $first, $rate = $size -split '\+'; "=== the first with $first, the second, where the windows are, with $rate`: $([Roll]::Put($both[0], 0, 0, 1280, 720, [int]$first, $true)), $([Roll]::Put($both[1], 1280, 0, 1280, 720, [int]$rate, $false)), now $([Roll]::Devices())"; [Seams]::Hz = [int]$rate; Start-Sleep 3 } else {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
  "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; [Seams]::Hz = if ($rate) { [int]$rate } else { 64 }; Start-Sleep 3 }
  foreach ($x in 'one', 'two', 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }
    $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\glass-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 5; [Hands]::Restore(); if ($left) { $null = [Roll]::MoveWindow([Roll]::Find('Hemoglobin'), $left + 20, 10, 980, 660, $true); Start-Sleep 1 }; rounds $x $false
    Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
  Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\glass-edge", '--no-first-run', '--no-default-browser-check', '--window-size=960,680', '--window-position=20,20', $page; Start-Sleep 9; if ($left) { $null = [Roll]::MoveWindow([Roll]::Find('Chrome_WidgetWin_1'), $left + 20, 10, 980, 660, $true); Start-Sleep 1 }; rounds 'Edge' $false
  Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Stop-Process $server -Force; exit 0
