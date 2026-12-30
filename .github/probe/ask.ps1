# ISSUE 41, THE PAGE AT ITS TOP: one small square that fades, and nothing else, in a window that fills the screen: how many calls of requestAnimationFrame in each of 14 seconds? Screens that pretend.
$env:ONLY = '0.6.7,0.7.3,0.7.4,Edge 2560x1440@280,2560x1440@60 3'
# Since 21:30 on 30 December the page also says how far apart the calls were.
# ONLY='0.6.7,0.7.3,0.7.4,next,Edge 2560x1440@280,2560x1440@60 2': versions as they were published, the build in next/, and Edge; the screens; and how many rounds, each in another order.
$names, $screens, $rounds = $env:ONLY -split ' '; $names = $names -split ','; $rounds = if ($rounds) { [int]$rounds } else { 1 }
$rates = ($screens -split ',' | ForEach-Object { "<g_refresh_rate>$(($_ -split '@')[1])</g_refresh_rate>" } | Sort-Object -Unique) -join ''
$s = (Get-Content .github\probe\roll.ps1 -Raw).Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual')
# On Windows 11 for ARM the screen that pretends has a driver of its own.
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { $s = $s.Replace('Signed-Driver-v24.12.24-x64.zip', 'Signed-Driver-v24.12.24-ARM64.zip').Replace("FullName -Match 'x64'", "FullName -Match 'ARM64'") }
Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {')); $ProgressPreference = 'SilentlyContinue'
$log = "$PWD\out\beat41.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in $names) { if ($x -match '^\d') { mkdir "p-$x" -Force | Out-Null; Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/download/v$x/hemoglobin-windows-x86_64.zip" -OutFile "p-$x.zip" -UseBasicParsing; & "$env:SystemRoot\System32\tar.exe" -xf "p-$x.zip" -C "p-$x" } elseif ($x -ne 'Edge') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" } }
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
foreach ($size in $screens -split ',') {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if (-not $has_one) { $has_one = $true; pretended }; "=== $size`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3; "a beat of the compositor: $([Math]::Round([Roll]::Beat(), 2)) ms"
  foreach ($k in 1..$rounds) { $order = if ($k % 2) { $names } else { $names[($names.Count - 1)..0] }
    foreach ($x in $order) { $from = @(Get-Content $log).Count; $page = "http://127.0.0.1:8765/beat41.html?hz=$rate"
      if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\b41-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', $page; Start-Sleep 3; $w = [Roll]::Find('Chrome_WidgetWin_1') }
      else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\b41-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\p-$x\hemo.exe" $page; $env:LOCALAPPDATA = $was; Start-Sleep 3; $w = [Roll]::Find('Hemoglobin') }
      $null = [Roll]::ShowWindow($w, 3); foreach ($i in 1..60) { if (@(Get-Content $log | Select-Object -Skip $from | Where-Object { $_ -match '"all"' })) { break }; Start-Sleep -Milliseconds 500 }
      $o = Get-Content $log | Select-Object -Skip $from | Where-Object { $_ -match '^\{.*"all"' } | Select-Object -Last 1; $o = if ($o) { $o | ConvertFrom-Json }; "  $($x.PadRight(6)) $(if ($o) { "$($o.all)  ($($o.size)); $($o.gaps)" } else { 'said nothing' })"
      if ($k -eq 1) { [Hands]::Shot("$PWD\out\$x-$rate.png") }; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
}
Stop-Process $server -Force; exit 0
