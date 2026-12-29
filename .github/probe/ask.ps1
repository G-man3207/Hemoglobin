# How long a page with pictures from ten other hosts takes where the name server is late, or silent, with what it says of IPv6, or of IPv4: ours (next/, and old/ beside it) and Edge. Only names under .example go to that server.
$env:ONLY = 'old-first'
mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption)"
$adapter = (Get-NetRoute -DestinationPrefix 0.0.0.0/0 | Sort-Object RouteMetric | Select-Object -First 1).InterfaceIndex
# Windows asks for IPv6 only where the computer has such an address itself.
New-NetIPAddress -InterfaceIndex $adapter -IPAddress 2001:db8::9 -PrefixLength 64 -ErrorAction SilentlyContinue | Out-Null; Add-DnsClientNrptRule -Namespace '.example' -NameServers '127.0.0.1'; Start-Sleep 5
$who = [ordered]@{}; foreach ($x in 'next', 'old') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "at-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "at-$x" hemo.exe; $who[$x] = "$PWD\at-$x\hemo.exe" } }; $who['edge'] = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
$web = Start-Process python ".github\probe\web.py out\said.txt" -PassThru -WindowStyle Hidden; '' | Set-Content out\said.txt -Encoding ascii; $k = 0
# The first of all waits for the first start of the name server: the second time is what counts.
foreach ($late in @(5, 5), @(5, 5), @(5, 2000), @(5, -1), @(2000, 5)) { "=== names for IPv4 after $($late[0]) ms, for IPv6 after $($late[1]) ms"
  foreach ($x in $(if ($env:ONLY -eq 'old-first') { 'old', 'next', 'edge' } else { @($who.Keys) })) { $k++; $dns = Start-Process python ".github\probe\dns.py $($late[0]) $($late[1]) out\asked$k.txt" -PassThru -WindowStyle Hidden; Start-Sleep 1; Clear-DnsClientCache; $url = "http://www.example:8123/?$k"
    if ($x -eq 'edge') { Start-Process $who[$x] "--headless=new --user-data-dir=$env:TEMP\slow$k --no-first-run $url" } else { $null = & $who[$x] --session "s$k" open about:blank; Start-Process $who[$x] "--session s$k open $url" -WindowStyle Hidden }
    $line = $null; foreach ($i in 1..250) { Start-Sleep -Milliseconds 200; $line = Get-Content out\said.txt | Where-Object { $_ -match "^$k&" }; if ($line) { break } }
    $asked = @(Get-Content "out\asked$k.txt"); "  ${x}: $(if ($line) { $line -replace '^\d+&' -replace '&', ', ' -replace '=', ' ' } else { 'nothing after 50 s' }); asked $(@($asked | Where-Object { $_ -match ' A ' }).Count) for IPv4, $(@($asked | Where-Object { $_ -match ' AAAA ' }).Count) for IPv6"
    if ($x -eq 'edge') { Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force } else { $null = & $who[$x] --session "s$k" quit }; Stop-Process $dns -Force -ErrorAction SilentlyContinue; Start-Sleep 1 } }
Get-DnsClientNrptRule | Remove-DnsClientNrptRule -Force; Stop-Process $web -Force; exit 0
