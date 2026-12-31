# HOW EVENLY A PAGE GOES BY, AS THE COMPOSITOR OF WINDOWS SHOWS IT (Desktop Duplication, so any way to the screen counts, a chain of pictures as well): old/, next/ and Edge, on screens that pretend. ONLY='x 1920x1080@60,1920x1080@144'. notch: single turns of the wheel; wheel: one each 60 ms; pad: a small step each 8 ms; self: the page moves itself by 7 pixels with each picture.
$env:ONLY = 'x 1920x1080@60,1920x1080@144'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\$(if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'vcvarsarm64' } else { 'vcvars64' }).bat`" >nul && cl /nologo /O2 .\.github\probe\glide.c /Feglide.exe" | Select-String 'error|warning'; python .github\probe\ruler.py .github\probe\ruler.png
$log = "$PWD\out\glide.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; (Get-Process -Id $PID).PriorityClass = 'High'
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }; "=== $size`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3
  foreach ($x in 'one', 'two', 'Edge', 'two', 'one') { $page = 'http://127.0.0.1:8765/glide.html'
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\glide-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', $page; Start-Sleep 9; $w = [Roll]::Find('Chrome_WidgetWin_1') }
    else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\glide-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 6; [Hands]::Restore(); $w = [Roll]::Find('Hemoglobin') }
    $null = [Roll]::ShowWindow($w, 3); Start-Sleep 2; [Hands]::Do(@('click', 700, 640)); Start-Sleep 1; [Hands]::Shot("$PWD\out\$x-$($size -replace '\W', '-').png"); $script:round++
    foreach ($how in 'notch', 'wheel', 'pad', 'self') { "$x, $(& .\glide.exe $how 60 600 $(1000.0 / [double]$rate) "out\$x-$rate-$how-$script:round.txt")" }
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
}
Stop-Process $server -Force; exit 0
