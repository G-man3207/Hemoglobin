# The website's line on Windows on ARM (ON=windows-11-arm): install.ps1 of a branch (install.txt, put there by hand) with both zips of a run of win-arm-pack.sh behind a server of this machine. Which program comes, by the usual PowerShell and by the 32-bit one that Windows translates; over the released one for Intel that runs meanwhile; and does it go again.
$ErrorActionPreference = 'Continue'; $at, $to = 'http://127.0.0.1:8766', "$env:LOCALAPPDATA\Programs\Hemoglobin"; mkdir web, out -Force | Out-Null
Get-ChildItem next -Recurse -Filter 'hemoglobin-windows-*.zip' | Copy-Item -Destination web
"# version 0.7.1`n" + ((Get-ChildItem web\*.zip | ForEach-Object { "$((Get-FileHash $_).Hash.ToLower())  $($_.Name)" }) -join "`n") | Set-Content web\SHA256SUMS -Encoding ascii; Get-Content web\SHA256SUMS
(Get-Content .github\probe\install.txt -Raw).Replace('https://github.com/G-man3207/Hemoglobin/releases/latest/download', $at) | Set-Content web\install.ps1
$server = Start-Process python '-m http.server 8766 --bind 127.0.0.1 --directory web' -PassThru -WindowStyle Hidden; Start-Sleep 2
function kind($f) { $b = [IO.File]::ReadAllBytes($f); $p = [BitConverter]::ToInt32($b, 60); switch ([BitConverter]::ToUInt16($b, $p + 4)) { 0xAA64 { 'for ARM' } 0x8664 { 'for x86-64' } default { "for $_" } } }
function look($what) { "$what`: hemo.exe $(kind "$to\hemo.exe"), Hemoglobin.exe $(kind "$to\Hemoglobin.exe"), $(& "$to\hemo.exe" --version); it says of itself: $((& "$to\hemo.exe" --once open 'data:text/html,<p>here' 2>&1 | Out-String) -replace '\s+', ' ')" }
"$((Get-CimInstance Win32_OperatingSystem).Caption), this shell $env:PROCESSOR_ARCHITECTURE"
'=== the released one first, as people have it'; powershell -NoProfile -Command 'irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex' 2>&1 | Out-String; look 'there'
Start-Process "$to\Hemoglobin.exe" 'data:text/html,<title>runs</title>'; Start-Sleep 5; "its processes: $(@(Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue).Count)"
'=== the new line over it, while it runs'; powershell -NoProfile -Command "irm $at/install.ps1 | iex" 2>&1 | Out-String; look 'there'
Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
'=== by the 32-bit PowerShell'; Remove-Item $to -Recurse -Force; & C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe -NoProfile -Command "'this shell ' + `$env:PROCESSOR_ARCHITECTURE; irm $at/install.ps1 | iex" 2>&1 | Out-String; look 'there'
'=== by PowerShell 7'; pwsh -NoProfile -Command "irm $at/install.ps1 | iex" 2>&1 | Out-String; look 'there'; (Get-ChildItem $to).Name -join ', '
Start-Process "$to\Hemoglobin.exe" 'data:text/html,<title>runs</title>'; Start-Sleep 4; "a window: $(@(Get-Process Hemoglobin, hemo | Where-Object MainWindowTitle | ForEach-Object MainWindowTitle) -join ' | ')"; & "$to\hemo.exe" quit; Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
'=== and it goes again'; $remove = (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Hemoglobin).UninstallString; cmd /c $remove; "left: $(Test-Path $to)"
Stop-Process $server; exit 0
