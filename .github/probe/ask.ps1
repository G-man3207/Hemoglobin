# What people do each day on Windows around a browser: a path in the address bar, a second start, a download in its folder, a table for Excel, bookmarks of Chrome, Edge and Firefox, the menu keys.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 200; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ }); ($all | Select-Object -Skip $from) -join ' | '; $script:from = $all.Count }
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition
function windows { $o = @(); foreach ($w in $A::RootElement.FindAll($S::Children, $any)) { if ($w.Current.ClassName -match 'Hemoglobin|CabinetWClass') { $o += "$($w.Current.ClassName) '$($w.Current.Name)'" } }; $o -join ', ' }
function ours { $A::RootElement.FindAll($S::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function named($name) { foreach ($w in ours) { foreach ($e in $w.FindAll($S::Descendants, $any)) { if ($e.Current.Name -match $name) { $e } } } }
function press($e) { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
# Bookmarks of others, where they keep them.
$marks = { param($title) '{"roots":{"bookmark_bar":{"children":[{"type":"url","name":"' + $title + '","url":"https://a.example/' + $title + '"},{"type":"folder","name":"Work","children":[{"type":"url","name":"In a folder of ' + $title + '","url":"https://b.example/"}]}],"name":"Bookmarks bar","type":"folder"},"other":{"children":[],"name":"Other","type":"folder"},"synced":{"children":[],"name":"Mobile","type":"folder"}},"version":1}' }
foreach ($x in @('Google\Chrome', 'ChromeMark'), @('Microsoft\Edge', 'EdgeMark')) { $f = "$env:LOCALAPPDATA\$($x[0])\User Data\Default"; mkdir $f -Force | Out-Null; [IO.File]::WriteAllText("$f\Bookmarks", (& $marks $x[1])) }
Start-Process .\hemo.exe 'http://127.0.0.1:8765/daily.html'; Start-Sleep 5; hands by 1 1 click 500 500 wait 300
'=== a path in the address bar'
Set-Content C:\Users\Public\seite.html '<title>Seite</title><h1>Hallo</h1>'
foreach ($x in 'C:\Users\Public\seite.html', '"C:\Users\Public\seite.html"', 'C:\Windows\win.ini', 'C:\Users\Public', 'c:/users/public/seite.html', 'C:\nowhere\x.html') { hands key ctrl+t wait 500 text $x key enter wait 1800; "  ${x}: $([Hands]::Title())"; shot "path"; hands key ctrl+w wait 400 }
'=== started once more while it runs'; "  before: $(windows)"; Start-Process .\hemo.exe; Start-Sleep 4; "  after: $(windows)"; shot 'second-start'; "  in front: $([Hands]::Front())"
if (@(ours).Count -gt 1) { hands key alt+f4 wait 1500 }; "  and one closed: $(windows)"
'=== a download, and its folder'; hands click 40 226 wait 2500; said; shot download; hands key ctrl+j wait 1500; shot downloads
$e = named 'folder|Show' | Select-Object -First 8; "  offers: $(($e | ForEach-Object { $_.Current.Name }) -join ', ')"; $x = $e | Where-Object { $_.Current.Name -match 'folder' } | Select-Object -First 1; if ($x) { try { press $x } catch { "  $_" }; Start-Sleep 4; "  windows: $(windows)"; "  in front: $([Hands]::Front())"; shot folder; (New-Object -ComObject Shell.Application).Windows() | ForEach-Object { "  marked there: $(@($_.Document.SelectedItems() | ForEach-Object { $_.Name }) -join ', ')"; $_.Quit() } }
'=== a table for Excel'; [Hands]::Restore(); hands wait 500 key escape wait 300; $r = [Hands]::Place(); hands click 500 500 wait 300
foreach ($k in @('f8', 'all of it'), @('f9', 'from May to 7')) { hands key $k[0] wait 200 key ctrl+c wait 600; "  $($k[1]), text: $([System.Windows.Forms.Clipboard]::GetText() -replace "`r", '\r' -replace "`n", '\n' -replace "`t", '\t')"; "  html: $([System.Windows.Forms.Clipboard]::GetText('Html') -replace "`r?`n", ' ')" }
'=== bookmarks of others'; hands key ctrl+shift+o wait 1800; shot bookmarks; $e = named 'Import|Chrome|Edge|Firefox'; "  offers: $(($e | ForEach-Object { "$($_.Current.ControlType.ProgrammaticName -replace '.*\.') $($_.Current.Name)" }) -join ', ')"
foreach ($who in 'Chrome', 'Edge') { $x = named "$who" | Where-Object { $_.Current.ControlType.ProgrammaticName -match 'Button|MenuItem|Hyperlink' } | Select-Object -First 1; if (-not $x) { $y = named '^Import' | Select-Object -First 1; if ($y) { try { press $y } catch { "  $_" }; Start-Sleep 1; shot "import"; $x = named "$who" | Where-Object { $_.Current.ControlType.ProgrammaticName -match 'Button|MenuItem|Hyperlink|RadioButton' } | Select-Object -First 1 } }; if ($x) { try { press $x } catch { "  $_" }; Start-Sleep 2 }; "  after ${who}: $((named 'Mark|In a folder' | ForEach-Object { $_.Current.Name } | Select-Object -Unique) -join ', ')"; shot "from-$who" }
'=== the menu keys'; hands key escape wait 300 key ctrl+l wait 200 text 'http://127.0.0.1:8765/daily.html' key enter wait 1500 click 500 500 wait 300; $null = said
hands key tab key tab wait 300 key shift+f10 wait 800; shot 'shift-f10'; "  Shift+F10: $(said)"; hands key escape wait 400 key '#5D' wait 800; shot 'menu-key'; "  the menu key: $(said)"; hands key escape wait 400 key alt wait 700; shot alt; "  Alt alone: $(said)"; hands key escape wait 400 key f10 wait 700; shot f10; "  F10: $(said)"; hands key escape wait 400 key f6 wait 500; shot f6; "  F6: $(said)"
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
