# Notifications with the picture that a page gives them, and one that stays until somebody answers: what Windows got, what it shows, and which files stay behind.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $n = 0; function shot($what) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$what.png") }; function title($what) { "$what`: $([Hands]::Title())" }
$server = Start-Process python ".github\probe\serve.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version
$null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
function toasts($what) { "$what`: $(([Windows.UI.Notifications.ToastNotificationManager]::History.GetHistory('Hemoglobin') | ForEach-Object { "$($_.Tag) $($_.Content.GetXml())" }) -join "`n    ")" }
function files { "files: $((Get-ChildItem $env:TEMP -Filter 'hemo-notice-*' -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')" }
function press($name) { $all = [System.Windows.Automation.AutomationElement]::RootElement.FindAll('Descendants', (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty), $name)); foreach ($x in $all) { try { $x.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); return "pressed $name" } catch { } }; "no $name" }
Start-Process .\hemo.exe 'http://127.0.0.1:8765/notes.html'; Start-Sleep 6; [Hands]::Restore(); hands wait 500
press 'Notify'; hands wait 1200; press 'Allow'; hands wait 1800; shot 'face'; title 'first'; toasts 'in the center'; files
Get-ChildItem $env:TEMP -Filter 'hemo-notice-*' | Select-Object -First 1 | ForEach-Object { Copy-Item $_.FullName out\face-as-file.png }
hands wait 3800; shot 'again'; title 'second'; toasts 'in the center'; files
hands wait 5000; shot 'stays'; title 'third'; toasts 'in the center'
hands wait 12000; shot 'stays-still'; title '12 s later'
hands key win+n wait 2500; shot 'center'; hands key escape wait 500
Get-Process hemo | Measure-Object | ForEach-Object { "processes: $($_.Count)" }; [Hands]::Restore(); hands key alt+f4 wait 3000
"after the end: $(@(Get-Process hemo -ErrorAction SilentlyContinue).Count) processes; $(toasts 'in the center'); $(files)"
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
