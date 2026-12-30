# HOW SOON THE COMPOSITOR OF WINDOWS SHOWS WHAT A WINDOW DRAWS AFTER A REST, by the way that the window tells it: compose.cpp. On Windows 2022 (the compositor of Windows 10) and 2025 (that of Windows 11).
$env:ONLY = 'x now gdi,gdi+flush,flip,gdi+quiet,gdi+flush+quiet 24 3'
# ONLY='x costs': what a chain of pictures would cost us.
# ONLY='x 1920x1080@60,1920x1080@144 gdi,gdi+flush 24 3': screens that pretend to have such a rate (none: the one that is there), the ways, how many times each, and rounds.
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {')); $words = "$env:ONLY" -split ' '
$sizes = if ($words[1]) { $words[1] -split ',' } else { 'as it is', '1920x1080@60', '1920x1080@144', '1920x1080@280' }; $ways = if ($words[2]) { $words[2] -split ',' } else { 'gdi', 'gdi+flush', 'gdi+commit', 'gdi+pixel', 'gdi+chain', 'gdi+border', 'gdi+move', 'gdi+wait', 'flip', 'surface', 'gdi+quiet', 'gdi+flush+quiet', 'gdi+commit+quiet', 'flip+quiet' }
$times = if ($words[3]) { [int]$words[3] } else { 16 }; $rounds = if ($words[4]) { [int]$words[4] } else { 1 }
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
$kit = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'vcvarsarm64.bat' } else { 'vcvars64.bat' }
cmd /c "`"$vs\VC\Auxiliary\Build\$kit`" >nul && cl /nologo /O2 /EHsc /std:c++17 .\.github\probe\compose.cpp /Fecompose.exe" | Select-String 'error|warning'
# A screen that pretends, and that can do nothing but this one size and rate: Windows 2025 takes the first of a list and lets nobody choose another.
function only($wide, $high, $rate) {
  if (-not (Test-Path vdd)) { Invoke-WebRequest https://github.com/VirtualDrivers/Virtual-Display-Driver/releases/download/25.5.2/Signed-Driver-v24.12.24-x64.zip -OutFile vdd.zip -UseBasicParsing; Expand-Archive vdd.zip vdd -Force; Invoke-WebRequest https://github.com/nefarius/nefcon/releases/download/v1.21.1/nefcon_v1.21.1.zip -OutFile nefcon.zip -UseBasicParsing; Expand-Archive nefcon.zip nefcon -Force; $script:real = [Roll]::First() }
  mkdir C:\VirtualDisplayDriver -Force | Out-Null; $xml = Get-Content (Get-ChildItem vdd -Recurse -Filter vdd_settings.xml | Select-Object -First 1).FullName -Raw
  $xml = $xml -replace '(?s)<g_refresh_rate>.*</g_refresh_rate>', "<g_refresh_rate>$rate</g_refresh_rate>" -replace '(?s)<resolutions>.*</resolutions>', "<resolutions><resolution><width>$wide</width><height>$high</height><refresh_rate>$rate</refresh_rate></resolution></resolutions>"; Set-Content C:\VirtualDisplayDriver\vdd_settings.xml $xml -Encoding utf8
  $there = Get-PnpDevice -Class Display -ErrorAction SilentlyContinue | Where-Object { $_.HardwareID -contains 'Root\MttVDD' }
  if ($there) { $null = pnputil /restart-device $there.InstanceId; Start-Sleep 6 } else {
    $inf = (Get-ChildItem vdd -Recurse -Filter MttVDD.inf | Select-Object -First 1).FullName; $tool = (Get-ChildItem nefcon -Recurse -Filter nefconc.exe | Where-Object FullName -Match 'x64' | Select-Object -First 1).FullName
    $signer = (Get-AuthenticodeSignature (Get-ChildItem vdd -Recurse -Filter *.cat | Select-Object -First 1).FullName).SignerCertificate; $store = New-Object System.Security.Cryptography.X509Certificates.X509Store 'TrustedPublisher', 'LocalMachine'; $store.Open('ReadWrite'); $store.Add($signer); $store.Close()
    $null = & $tool --create-device-node --hardware-id 'Root\MttVDD' --class-name Display --class-guid '4D36E968-E325-11CE-BFC1-08002BE10318' 2>&1; $null = & $tool --install-driver --inf-path $inf 2>&1; Start-Sleep 8 }
  "  with it: $([Roll]::Devices()); the other one off: $([Roll]::Put($script:real, 0, 0, 0, 0, 0, $false))"; Start-Sleep 3
}
# The questions of a new Windows 11 lie above everything.
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 3; [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep 1; [Hands]::Shot("$PWD\out\begin.png")
if ($words[1] -eq 'costs') { foreach ($x in @(1280, 800), @(1920, 1080), @(2560, 1440)) { "=== $($x -join ' x ')"; .\compose.exe costs @x }; exit 0 }
foreach ($size in $sizes) {
  if ($size -match '(\d+)x(\d+)@(\d+)') { only ([int]$Matches[1]) ([int]$Matches[2]) ([int]$Matches[3]) }; "=== $size`: $([Roll]::Devices()), a beat $([Math]::Round([Roll]::Beat(), 2)) ms"
  foreach ($round in 1..$rounds) { foreach ($way in $ways) { "  $(& .\compose.exe $way $times 2>&1)" } }
}
[Hands]::Shot("$PWD\out\end.png"); exit 0
