# How many pictures of a list that scrolls and grows are torn, how even the steps are, beat by beat, and what each picture costs, on screens with real beats that pretend (only Windows 2022 can do that): each
$env:ONLY = 'box&static&still&busy&large 1280x720@144,1280x720@60'
# picture as the compositor made it (eye.c), the old build (old/), the new one (next/) and Edge. ONLY='QUERY SCREENS': the query is for seams.html ('x' for none, 'cost=0' without scripts that compute for 25 ms
# with each new row, 'still' rows keep their height, 'large' the windows fill the screen: 'cost=0&large', 'box' all of it scrolls in a box of the page, 'spin=2': another program spins on twice as many threads as there are processors), the screens as 1280x720@60,1920x1080@60*150 (at 150 %), or 144+60: two of them, the windows on the second.
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$page = "http://127.0.0.1:8765/seams.html$(if ($url -ne 'x') { "?$url" })"; $is_large = $url -match 'large'
$s = (Get-Content .github\probe\seams.ps1 -Raw) -replace 'Add-Type -Path .*'; Invoke-Expression $s.Substring(0, $s.IndexOf("foreach (`$x in 'one', 'two', 'two', 'one')"))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\eye.c /Feeye.exe" | Select-String 'error|warning'
[Seams]::Eye = "$PWD\eye.exe"; $left = 0
if ($sizes -match '\+') { $left = 1280; Invoke-Expression "function pretended { $(${function:pretended}.ToString() -replace 'Set-Content C:', '$xml = $xml -replace ''<count>1</count>'', ''<count>2</count>'' -replace ''</global>'', ''HZ_HERE</global>''; Set-Content C:' -replace 'HZ_HERE', (([regex]::Matches("$sizes", '\d+') | ForEach-Object Value | Sort-Object -Unique | ForEach-Object { "<g_refresh_rate>$_</g_refresh_rate>" }) -join '')) }"; pretended; $both = @([regex]::Matches([Roll]::Devices(), '\\\\\.\\DISPLAY\d+(?= Virtual)') | ForEach-Object Value) }
[Seams]::Left = $left
if ("$env:ONLY" -match 'spin=(\d+)') {
  $threads = [int]$Matches[1] * [Environment]::ProcessorCount; (Get-Process -Id $PID).PriorityClass = 'High'
  Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\spin.exe" 'using System.Threading; public static class P { static double x; public static void Main(string[] a) { for (int i = 0; i < int.Parse(a[0]); i++) new Thread(() => { double y = 1; while (true) { for (int k = 0; k < 1000000; k++) y = y * 1.0000001 + 0.5; x = y; } }).Start(); } }'
  $quiet = ${function:rounds}.ToString(); ${function:calm_rounds} = $quiet
  # The program that looks and the one that turns the wheel have to be there in time.
  function rounds($x, $y) { $spin = Start-Process .\spin.exe $threads -PassThru -WindowStyle Hidden; Start-Sleep 1; calm_rounds $x $y; Stop-Process $spin -Force }
  "$threads threads spin meanwhile"
}
# The window as large as it is asked for, and on the right screen.
function put_window($kind) { $w = [Roll]::Find($kind); if ($left) { $null = [Roll]::MoveWindow($w, $left + 20, 10, 980, 660, $true) }; if ($is_large) { $null = [Roll]::ShowWindow($w, 3) }; Start-Sleep 1 }
foreach ($size in $sizes) {
  $where, $percent = $size -split '\*'; [Hands]::Scale(0)
  if ($left) { $first, $rate = $where -split '\+'; "=== $size`: $([Roll]::Put($both[0], 0, 0, 1280, 720, [int]$first, $true)), $([Roll]::Put($both[1], 1280, 0, 1280, 720, [int]$rate, $false)), now $([Roll]::Devices())" }
  else {
    $part, $rate = $where -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
    "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"
  }
  [Seams]::Hz = if ($rate) { [int]$rate } else { 64 }; Start-Sleep 3; if ($percent) { [Hands]::Scale([array]::IndexOf(@('100', '125', '150', '175', '200', '225'), $percent)); Start-Sleep 3 }
  foreach ($x in 'one', 'two', 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }
    $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\glass-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 5; [Hands]::Restore(); put_window 'Hemoglobin'; rounds $x $false
    Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
  Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\glass-edge", '--no-first-run', '--no-default-browser-check', '--window-size=960,680', '--window-position=20,20', $page; Start-Sleep 9; put_window 'Chrome_WidgetWin_1'; rounds 'Edge' $false
  Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
Stop-Process $server -Force; exit 0
