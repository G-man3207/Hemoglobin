# Whether this computer has a graphics card, what it can unpack, and what Chrome makes of it (out/gpu.png).
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\chip.cs
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name), driver $($_.DriverVersion) of $($_.DriverDate), $($_.VideoModeDescription), $($_.PNPDeviceID)" }
Get-PnpDevice -Class Display -ErrorAction SilentlyContinue | Format-Table Status, FriendlyName, InstanceId -AutoSize | Out-String -Width 250
[Chip]::Say()
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
Start-Process $chrome "--user-data-dir=$env:TEMP\chip", '--no-first-run', '--no-default-browser-check', '--disable-search-engine-choice-screen', '--window-size=1000,740', '--window-position=0,0', 'about:blank'; Start-Sleep 7; hands click 500 400 wait 300 key ctrl+l wait 300 type 'chrome://gpu' key enter wait 4000
[Hands]::Shot("$PWD\out\gpu.png"); hands key end wait 1000; [Hands]::Shot("$PWD\out\gpu-end.png")
Set-Clipboard ' '; hands click 500 400 wait 300 key ctrl+a wait 500 key ctrl+c wait 1000; $t = Get-Clipboard -Raw; $t | Set-Content out\gpu.txt -Encoding utf8
$t -split "`r?`n" | Select-String 'GL_RENDERER|GPU0|GPU1|Video Decode|Decode |Hardware accelerated|Software only|Skia Backend|Direct Composition|Overlay|Driver v' | Select-Object -First 40 | ForEach-Object { "  $_" }
Get-Process chrome -ErrorAction SilentlyContinue | Stop-Process -Force; exit 0
