# What the live scanning of Windows Defender costs, which every user has and GitHub's machines have not: a page of 300 small files, fetched, and from the disk after a new start, and the first start of a program that is new here. Ours beside Chrome.
$env:ONLY = 'on'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding ascii
# Ours keeps only what came from the Internet, so the server has an address that looks like that.
netsh interface ipv4 add address 'Loopback Pseudo-Interface 1' 93.184.216.34 255.255.255.255 store=active | Out-Null; Start-Sleep 3; "the server has 93.184.216.34: $([bool](Get-NetIPAddress -IPAddress 93.184.216.34 -ErrorAction SilentlyContinue))"
$server = Start-Process node ".github\probe\serve300.js `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$t = Get-Date; foreach ($i in 1..100) { try { $null = Invoke-WebRequest 'http://93.184.216.34:8766/' -UseBasicParsing -TimeoutSec 2; break } catch { Start-Sleep -Milliseconds 200 } }; "the server answers after $([int]((Get-Date) - $t).TotalMilliseconds) ms"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$chrome = "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"; $url = 'http://93.184.216.34:8766/'
function now { [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() }
function count { @(Get-Content $log | Where-Object { $_ }).Count }
function scanned { $d = Get-Process MsMpEng -ErrorAction SilentlyContinue; if ($d) { [int]$d.TotalProcessorTime.TotalMilliseconds } else { 0 } }
# Starts it with this profile, waits until the page is there, and closes it as people do. Answers: ms from the start to there, ms of the page by itself, how many files were kept, ms of processor that Defender took.
function load($who, $folder, $program = '.\hemo.exe') {
  $had = count; $d = scanned; $t = now
  if ($who -eq 'chrome') { $null = Start-Process $chrome "--no-first-run --no-default-browser-check --user-data-dir=$PWD\p\$folder $url" -PassThru } else { $null = Start-Process $program "--profile $folder $url" -PassThru }
  foreach ($i in 1..1200) { if ((count) -gt $had) { break }; Start-Sleep -Milliseconds 50 }
  if ((count) -le $had) {
    "  NOTHING CAME of $who $folder in 60 s: '$([Hands]::Title())'" | Out-Host; [Hands]::Shot("$PWD\out\nothing-$who-$folder-$had.png")
    Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(hemo|chrome|node)' } | ForEach-Object { "    $($_.ProcessId) $($_.Name) $([int]($_.UserModeTime / 10000)) ms $($_.CommandLine)" } | Select-Object -First 12 | Out-Host
    Get-Process chrome, hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; return [pscustomobject]@{ all = 60000; page = 60000; kept = 0; scan = 0 }
  }
  $said = @(Get-Content $log | Where-Object { $_ })[-1]; $at = [long]($said -split ' ')[0]; $x = ($said -split ' ', 2)[1] | ConvertFrom-Json; Start-Sleep 3
  Get-Process chrome, hemo -ErrorAction SilentlyContinue | Where-Object MainWindowHandle -ne 0 | ForEach-Object { $null = $_.CloseMainWindow() }; Start-Sleep 3; Get-Process chrome, hemo -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 1
  [pscustomobject]@{ all = $at - $t; page = $x.page; kept = $x.kept; scan = (scanned) - $d }
}
function median($all) { $s = @($all | Sort-Object); $s[[int][math]::Floor($s.Count / 2)] }
function rounds($name) {
  "=== $name"
  foreach ($who in 'ours', 'chrome') {
    $first = @(); $second = @(); $third = @()
    foreach ($k in 1..3) { $f = "$name$who$k"; $first += load $who $f; $second += load $who $f; $third += load $who $f }
    foreach ($x in @('fetched, with an empty profile', $first), @('from the disk after a new start', $second), @('and once more', $third)) { "  {0,-7} {1,-32} page {2,5} ms, from the start {3,5} ms, Defender {4,5} ms, kept {5}   ({6})" -f $who, $x[0], (median $x[1].page), (median $x[1].all), (median $x[1].scan), (median $x[1].kept), (($x[1] | ForEach-Object { $_.page }) -join ' ') }
  }
}
function fresh($name) { foreach ($k in 1..2) { mkdir "C:\$name$k" -Force | Out-Null; $bytes = [IO.File]::ReadAllBytes("$PWD\hemo.exe"); $more = New-Object byte[] 16; (New-Object Random).NextBytes($more); [IO.File]::WriteAllBytes("C:\$name$k\hemo.exe", $bytes + $more); $x = load 'ours' "fresh$name$k" "C:\$name$k\hemo.exe"; $y = load 'ours' "fresh$name$k" "C:\$name$k\hemo.exe"; "  a program that is new here, $name $k`: page after $($x.all) ms, Defender $($x.scan) ms; the second time $($y.all) ms" } }
function state { $s = Get-MpComputerStatus; "Defender: live $($s.RealTimeProtectionEnabled), on access $($s.OnAccessProtectionEnabled), downloads $($s.IoavProtectionEnabled), behaviour $($s.BehaviorMonitorEnabled); exclusions: $((Get-MpPreference).ExclusionPath -join ', ')" }
state; $null = load 'ours' 'warm'; $null = load 'chrome' 'warmc'
if ($env:ONLY -ne 'on') { rounds 'off'; fresh 'off' }
Remove-MpPreference -ExclusionPath (Get-MpPreference).ExclusionPath -ErrorAction SilentlyContinue
try { Set-MpPreference -DisableRealtimeMonitoring $false -DisableIOAVProtection $false -DisableBehaviorMonitoring $false -DisableScriptScanning $false -ErrorAction Stop } catch { "it says: $_" }
foreach ($i in 1..30) { if ((Get-MpComputerStatus).RealTimeProtectionEnabled) { break }; Start-Sleep 2 }; Start-Sleep 5; state
$null = load 'ours' 'warm2'; $null = load 'chrome' 'warmc2'
rounds 'on'; fresh 'on'
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
