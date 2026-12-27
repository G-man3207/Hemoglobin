# Can the input method for Japanese be had on GitHub's Windows?
$ErrorActionPreference = 'Continue'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
[Environment]::OSVersion.VersionString
Get-WinUserLanguageList | Format-List LanguageTag, InputMethodTips
Get-ChildItem C:\Windows\System32\IME, C:\Windows\IME -ErrorAction SilentlyContinue | Select-Object FullName | Out-String
$from = Get-Date
$found = Get-WindowsCapability -Online | Where-Object Name -match 'Language.*(ja-JP|zh-CN|ko-KR)'
$found | Format-Table Name, State | Out-String -Width 150
$one = $found | Where-Object Name -match 'Basic.*ja-JP' | Select-Object -First 1
if ($one -and $one.State -ne 'Installed') { try { Add-WindowsCapability -Online -Name $one.Name | Out-String } catch { "no: $_" } }
"after $([int]((Get-Date) - $from).TotalSeconds) s"
$l = New-WinUserLanguageList ja-JP; $l.Add('en-US'); $l | Format-List LanguageTag, InputMethodTips; Set-WinUserLanguageList $l -Force
Start-Sleep 3
Start-Process notepad; Start-Sleep 3
[Hands]::Shot("$PWD\out\notepad.png")
# Alt+` turns the Japanese writing on.
[System.Windows.Forms.SendKeys]::SendWait('x'); Start-Sleep 1
[Hands]::Do(@('key', '#19', 'wait', 500, 'type', 'nihongo', 'wait', 1500)); [Hands]::Shot("$PWD\out\nihongo.png")
[Hands]::Do(@('key', 'space', 'wait', 1000, 'key', 'space', 'wait', 1500)); [Hands]::Shot("$PWD\out\candidates.png")
Get-ChildItem C:\Windows\System32\IME -Recurse -Filter *.dll -ErrorAction SilentlyContinue | Select-Object -First 30 FullName | Out-String
Get-Process ctfmon, TextInputHost, ChsIME, imejpmgr, imebroker -ErrorAction SilentlyContinue | Format-Table Name, Id
exit 0
