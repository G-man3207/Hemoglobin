# Whether a page of 300 small files always comes: forty starts with an empty profile, each with that page, from a server with a public address. If one doesn't come in 15 s: a picture, and where each thread of ours waits.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding ascii
netsh interface ipv4 add address 'Loopback Pseudo-Interface 1' 93.184.216.34 255.255.255.255 store=active | Out-Null
$server = Start-Process node ".github\probe\serve300.js `"$log`"" -PassThru -WindowStyle Hidden; $url = 'http://93.184.216.34:8766/'
$t = Get-Date; foreach ($i in 1..100) { try { $null = Invoke-WebRequest $url -UseBasicParsing -TimeoutSec 2; break } catch { Start-Sleep -Milliseconds 200 } }; "the server answers after $([int]((Get-Date) - $t).TotalMilliseconds) ms"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version
function count { @(Get-Content $log | Where-Object { $_ }).Count }
$cdb = 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe'; $times = @(); $failed = 0
foreach ($k in 1..40) {
  $had = count; $t = Get-Date; Start-Process .\hemo.exe "--profile starts$k $url"
  foreach ($i in 1..300) { if ((count) -gt $had) { break }; Start-Sleep -Milliseconds 50 }
  if ((count) -gt $had) { $times += [int]((Get-Date) - $t).TotalMilliseconds; Start-Sleep -Milliseconds $(if ($k % 2) { 100 } else { 900 }) } else {
    $failed++; "start ${k}: NOTHING in 15 s: '$([Hands]::Title())'"; [Hands]::Shot("$PWD\out\start-$k.png")
    foreach ($x in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'") { "=== $($x.ProcessId) $([int](($x.UserModeTime + $x.KernelModeTime) / 10000)) ms, $($x.ThreadCount) threads: $($x.CommandLine -replace '.*hemo.exe"? ?', '')"; if ($failed -le 2) { & $cdb -p $x.ProcessId -pv -c '~*kc 14; qd' 2>&1 | Where-Object { $_ -match '^\s*[.0-9# ]+\s+(Id:|\S+!|hemo)|^[0-9a-f]{2} ' } | ForEach-Object { "   $_" } } }
    if ($failed -ge 4) { break }
  }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; foreach ($i in 1..40) { if (-not (Get-Process hemo -ErrorAction SilentlyContinue)) { break }; Start-Sleep -Milliseconds 50 }
}
$s = @($times | Sort-Object); "came: $($s.Count), not: $failed; ms from the start: least $($s[0]), median $($s[[int]($s.Count / 2)]), most $($s[-1])"
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
