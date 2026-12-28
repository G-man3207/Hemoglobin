# Windows 11 on ARM (ON=windows-11-arm), whose emulator runs our program for Intel: does the website's line install it, does it start, how quick is it beside Edge, which is made for that processor, and what does it take.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$os = Get-CimInstance Win32_OperatingSystem; $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
"$($os.Caption) $($os.Version).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR), $($os.OSArchitecture), $($cpu.Name) x $env:NUMBER_OF_PROCESSORS, this shell $env:PROCESSOR_ARCHITECTURE, $([int]($os.TotalVisibleMemorySize / 1MB)) GB"
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 3
'--- the line of the website'; $t = Get-Date
try { irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex } catch { "it says: $_" }; "  after $([int]((Get-Date) - $t).TotalSeconds) s"
$hemo = "$env:LOCALAPPDATA\Programs\Hemoglobin\hemo.exe"
if (-not (Test-Path $hemo)) { $zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; $hemo = "$PWD\hemo.exe" }
'--- without a window'; foreach ($i in 1..3) { $t = Get-Date; $said = & $hemo --version 2>&1; "  $said after $([int]((Get-Date) - $t).TotalMilliseconds) ms, status $LASTEXITCODE" }
foreach ($url in 'data:text/html,<h1>hello</h1>', 'https://example.com/', 'https://en.wikipedia.org/wiki/Stockholm') { $t = Get-Date; $said = (& $hemo --once open $url 2>&1 | Out-String) -split "`n" | Select-Object -First 3; "  $url after $([int]((Get-Date) - $t).TotalMilliseconds) ms: $(($said -join ' | ') -replace '\s+', ' ')" }
'--- a window'; $exe = $hemo -replace 'hemo.exe$', 'Hemoglobin.exe'; if (-not (Test-Path $exe)) { $exe = $hemo }
foreach ($i in 1..3) { $t = Get-Date; Start-Process $exe 'https://en.wikipedia.org/wiki/Stockholm'; foreach ($k in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }; "  its window after $([int]((Get-Date) - $t).TotalMilliseconds) ms"
  foreach ($k in 1..300) { if ([Hands]::Title() -match 'Stockholm') { break }; Start-Sleep -Milliseconds 50 }; "  its title after $([int]((Get-Date) - $t).TotalMilliseconds) ms: $([Hands]::Title())"; Start-Sleep 4; shot "wikipedia-$i"
  if ($i -lt 3) { Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
"  $((Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(hemo|Hemoglobin)\.exe' } | ForEach-Object { "$(if ($_.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }) $([int]($_.PrivatePageCount / 1MB)) MB" }) -join ', ')"
hands key ctrl+t wait 800 type 'http://127.0.0.1:8765/speed.html?who=ours' key enter wait 25000; shot speed; Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"; Start-Process $edge "--user-data-dir=$env:TEMP\arm-edge", '--no-first-run', '--no-default-browser-check', 'http://127.0.0.1:8765/speed.html?who=edge'; Start-Sleep 15
Get-Content $log | Where-Object { $_ -match '^###' } | ForEach-Object { "  $_" }; Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force
'--- Speedometer'; foreach ($i in 1..2) { $said = & $hemo --session "arm$i" --once open 'https://browserbench.org/Speedometer3.1/?iterationCount=3&startAutomatically' then wait 'script=benchmarkClient._hasResults' 400000 then eval 'document.getElementById(`"result-number`").textContent' 2>&1 | Select-Object -Last 1; "  $said" }
Stop-Process $server -Force; exit 0
