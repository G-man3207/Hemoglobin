# How long after a key, a click or a turn of the wheel does one see what came of it? The old build (old/), the new one (next/) and Edge, on screens that pretend (Windows 2022), quiet and while another program spins on twice as many threads as there are processors. ONLY='x 1920x1080@60,1920x1080@144'. 'x 1920x1080@280 justtab': Ctrl+Tab between two plain pages.
$env:ONLY = 'x 2560x1440@280,2560x1440@60'
$s = Get-Content .github\probe\roll.ps1 -Raw; $rates = (($env:ONLY -split ' ')[1] -split ',' | ForEach-Object { "<g_refresh_rate>$(($_ -split '@')[1])</g_refresh_rate>" } | Sort-Object -Unique) -join ''; $s = $s.Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual'); Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\$(if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'vcvarsarm64' } else { 'vcvars64' }).bat`" >nul && cl /nologo /O2 .\.github\probe\felt.c /Fefelt.exe" | Select-String 'error|warning'
Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\spin.exe" 'using System.Threading; public static class P { static double x; public static void Main(string[] a) { for (int i = 0; i < int.Parse(a[0]); i++) new Thread(() => { double y = 1; while (true) { for (int k = 0; k < 1000000; k++) y = y * 1.0000001 + 0.5; x = y; } }).Start(); } }'
$log = "$PWD\out\felt.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; (Get-Process -Id $PID).PriorityClass = 'High'
$whats = @(@('key', 40, 100, 160), @('click', 40, 700, 160), @('wheel', 20, 500, 600)); if ($env:ONLY -match 'justwheel') { $whats = @(, @('wheel', 60, 500, 600)) } elseif ($env:ONLY -match 'justtab') { $whats = @(, @('tab', 30, 500, 600)) }
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }; "=== $size`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3
  foreach ($x in $(if ($env:ONLY -match 'justwheel') { 'one', 'two', 'two', 'one' } else { 'one', 'two', 'Edge' })) { $page = if ($env:ONLY -match 'justtab') { 'http://127.0.0.1:8765/felt.html?tab=a', 'http://127.0.0.1:8765/felt.html?tab=b' } else { 'http://127.0.0.1:8765/felt.html' }
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' (@("--user-data-dir=$env:TEMP\felt-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized') + $page); Start-Sleep 9; $w = [Roll]::Find('Chrome_WidgetWin_1') }
    else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\felt-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 6; [Hands]::Restore(); $w = [Roll]::Find('Hemoglobin') }
    $null = [Roll]::ShowWindow($w, 3); Start-Sleep 2; [Hands]::Shot("$PWD\out\$x-$($size -replace '\W', '-').png")
    foreach ($load in $(if ($env:ONLY -match 'justwheel|justtab') { , 0 } else { 0, 2 })) { $spin = if ($load) { Start-Process .\spin.exe "$($load * [Environment]::ProcessorCount)" -PassThru -WindowStyle Hidden }; Start-Sleep 1
      foreach ($what in $whats) { "$x, $(if ($load) { 'full load' } else { 'quiet' }), $(& .\felt.exe @what)" }
      if ($spin) { Stop-Process $spin -Force } }
    [Hands]::Shot("$PWD\out\$x-$($size -replace '\W', '-')-end.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
}
Stop-Process $server -Force; exit 0
