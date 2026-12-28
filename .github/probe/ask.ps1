# How many pictures of a list that scrolls and grows are torn, on screens with real beats (roll.ps1, 'x 1280x720@60,1280x720@144', or 'cost=0 1280x720@144' for a list whose scripts don't compute for 25 ms with each new row: they pretend, and only Windows 2022 can do that): each picture as the compositor made it (eye.c), and how even its steps are, beat by beat: the old build (old/), the new one (next/) and Edge.
$env:ONLY = 'cost=0 1280x720@144,1280x720@60'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$page = "http://127.0.0.1:8765/seams.html$(if ($url -ne 'x') { "?$url" })"
$s = (Get-Content .github\probe\seams.ps1 -Raw) -replace 'Add-Type -Path .*'; Invoke-Expression $s.Substring(0, $s.IndexOf("foreach (`$x in 'one', 'two', 'two', 'one')"))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\eye.c /Feeye.exe" | Select-String 'error|warning'
[Seams]::Eye = "$PWD\eye.exe"
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
  "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; [Seams]::Hz = if ($rate) { [int]$rate } else { 64 }; Start-Sleep 3
  foreach ($x in 'one', 'two', 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }
    $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\glass-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 5; [Hands]::Restore(); rounds $x $false
    Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
  Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\glass-edge", '--no-first-run', '--no-default-browser-check', '--window-size=960,680', '--window-position=20,20', $page; Start-Sleep 9; rounds 'Edge' $false
  Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Stop-Process $server -Force; exit 0
