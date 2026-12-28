# A session of Remote Desktop that loses its connection and comes back from a screen of another size, as from the office to the sofa: do ours and Edge go on, and what do they cost while nobody is connected? run.ps1 has them there.
mkdir out, C:\remote\out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C C:\remote hemo.exe; Copy-Item .github\probe\* C:\remote -Recurse -Force; icacls C:\remote /grant 'Everyone:(OI)(CI)F' /T /Q | Out-Null
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden
$pass = 'Rdp!' + [guid]::NewGuid().ToString().Substring(0, 8); net user rdpuser $pass /add | Out-Null; net localgroup 'Remote Desktop Users' rdpuser /add | Out-Null
$ts = 'HKLM:\System\CurrentControlSet\Control\Terminal Server'; Set-ItemProperty $ts fDenyTSConnections 0; Set-ItemProperty "$ts\WinStations\RDP-Tcp" UserAuthentication 0; Enable-NetFirewallRule -DisplayGroup 'Remote Desktop' -ErrorAction SilentlyContinue; Start-Service TermService -ErrorAction SilentlyContinue
New-Item HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE -Force | Out-Null; Set-ItemProperty HKLM:\SOFTWARE\Policies\Microsoft\Windows\OOBE DisablePrivacyExperience 1 -Type DWord
Set-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Run Remote 'powershell -ExecutionPolicy Bypass -WindowStyle Minimized -File C:\remote\run.ps1'
New-Item 'HKCU:\Software\Microsoft\Terminal Server Client' -Force | Out-Null; Set-ItemProperty 'HKCU:\Software\Microsoft\Terminal Server Client' AuthenticationLevelOverride 0 -Type DWord; cmdkey /generic:TERMSRV/127.0.0.2 /user:rdpuser "/pass:$pass" | Out-Null
try { Set-DisplayResolution -Width 1600 -Height 1200 -Force } catch { "resolution: $_" }; Start-Sleep 2
$from = Get-Date; Start-Process mstsc '/v:127.0.0.2 /w:1280 /h:800'
foreach ($i in 1..60) { Start-Sleep 3; if (Test-Path C:\remote\out\ready.txt) { break } }; Start-Sleep 12
"$((Get-Date).ToUniversalTime().ToString('HH:mm:ss')) the connection goes"; [Hands]::Shot("$PWD\out\console-with.png"); Get-Process mstsc | Stop-Process -Force; Start-Sleep 32; query session 2>&1 | Select-String rdpuser
"$((Get-Date).ToUniversalTime().ToString('HH:mm:ss')) and comes back, larger"; Start-Process mstsc '/v:127.0.0.2 /w:1500 /h:1000'
foreach ($i in 1..50) { Start-Sleep 3; if ($i -in 4, 14) { [Hands]::Shot("$PWD\out\console-back-$i.png") }; if (Test-Path C:\remote\out\done.txt) { break } }
"it took $([int]((Get-Date) - $from).TotalSeconds) s; $(query session 2>&1 | Out-String)"
Copy-Item C:\remote\out\* out -Force; if (Test-Path out\run.txt) { Get-Content out\run.txt | Where-Object { $_ -notmatch '^(\*|Windows PowerShell transcript|Start time|Username|RunAs|Configuration|Machine|Host App|Process ID|PS|Edition|Build|CLR|WSMan|Serial|End time)' } }; Get-Content out\errors.txt -ErrorAction SilentlyContinue; Get-Content $log | Where-Object { $_ -match '^\d\d:' }
logoff (((query session rdpuser 2>$null) -match 'rdpuser' -split '\s+')[3]) 2>$null; Stop-Process $server -Force; exit 0
