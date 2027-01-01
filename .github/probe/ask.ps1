# The newest release as people get it: the public line, the start menu, a link, and away again.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
# Windows 11 on ARM asks for its privacy settings there, over the whole screen.
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
$n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex
"--- by its name: $(hemo --version)"
Get-ChildItem $env:LOCALAPPDATA\Programs\Hemoglobin | Format-Table Name, Length | Out-String
$link = "$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"
"in the start menu: $(Test-Path $link)"
$from = Get-Date; Start-Process $link
foreach ($i in 1..1000) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 10 }
"its window came after $([int]((Get-Date) - $from).TotalMilliseconds) ms"
foreach ($ms in 500, 1500, 5000) { Start-Sleep -Milliseconds ([Math]::Max(1, $ms - ((Get-Date) - $from).TotalMilliseconds)); shot "start-$ms" }
# At the first sign-in Windows 11 has its Start menu open, which takes the keys.
hands key escape wait 700; [Hands]::Restore(); hands wait 500 by 1 1 type 'en.wikipedia.org/wiki/Hemoglobin' key enter wait 7000; shot wikipedia; "title: $([Hands]::Title())"
# As Windows opens a link once somebody has picked it for that.
$class = (Get-ItemProperty "HKCU:\$((Get-ItemProperty HKCU:\Software\RegisteredApplications).Hemoglobin)\URLAssociations").https
$command = (Get-Item "HKCU:\Software\Classes\$class\shell\open\command").GetValue(''); "links: $command"
cmd /c ($command -replace '%1', 'https://example.com/'); hands wait 3000; shot link; "title: $([Hands]::Title())"
Get-Process Hemoglobin, hemo -ErrorAction SilentlyContinue | Format-Table Name, Id, @{n='MB';e={[int]($_.PrivateMemorySize64/1MB)}} | Out-String
hemo --once open https://example.com/ | Select-Object -First 1
$r = [Hands]::Place(); hands click ($r.Width - 23) 18 wait 3000; shot closed; "left after its button: $((Get-Process Hemoglobin -ErrorAction SilentlyContinue | Measure-Object).Count)"
$remove = (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Hemoglobin).UninstallString; "remove: $remove"
cmd /c $remove
"gone: $(-not (Test-Path $env:LOCALAPPDATA\Programs\Hemoglobin)) $(-not (Test-Path $link))"
exit 0
