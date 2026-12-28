# Showing others a window or the screen in a call: getDisplayMedia in ours (next/), with the picker of Windows. What the page sees, how it follows the window, and how it ends.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { Start-Sleep -Milliseconds 300; $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8 | Where-Object { $_ }); (($all | Select-Object -Skip $from) -join ' | ') -replace '### /', ''; $script:from = $all.Count }
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition; $item = [System.Windows.Automation.ControlType]::ListItem
function picker { $A::RootElement.FindAll($S::Children, $any) | Where-Object { $_.Current.Name -match '^Capture with' } | Select-Object -First 1 }
function part($p, $id) { $p.FindFirst($S::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::AutomationIdProperty, $id)) }
function items($p) { $p.FindAll($S::Descendants, $any) | Where-Object { $_.Current.ControlType -eq $item } }
function ours { $A::RootElement.FindAll($S::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function named($name) { foreach ($w in ours) { foreach ($e in $w.FindAll($S::Descendants, $any)) { if ($e.Current.Name -match $name) { $e } } } }
function press($e) { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() }
function shares { @(Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -match '--share' }) }
function choose($what, $screen) {
  $p = $null; foreach ($k in 1..30) { $p = picker; if ($p) { break }; Start-Sleep -Milliseconds 200 }; if (-not $p) { '  NO PICKER'; shot 'no-picker'; return }
  Start-Sleep -Milliseconds 800
  if ($screen) { $c = part $p 'ItemFilterComboBox'; $c.GetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern).Expand(); Start-Sleep -Milliseconds 700; $x = $c.FindAll($S::Children, $any) | Where-Object { $_.Current.Name -match 'screen|display' } | Select-Object -First 1; $x.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select(); Start-Sleep -Milliseconds 500; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 1; $p = picker }
  "  the picker '$($p.Current.Name)': $((items $p | ForEach-Object { $_.Current.Name }) -join ' | ')"
  if ($what -eq '') { shot 'picker'; press (part $p 'CancelButton'); return }
  $x = items $p | Where-Object { $_.Current.Name -match $what } | Select-Object -First 1; if (-not $x) { "  not there: $what"; return }; $x.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select(); Start-Sleep -Milliseconds 500; shot 'picked'
  foreach ($k in 1..3) { try { press (part (picker) 'AcceptButton'); break } catch { Start-Sleep -Milliseconds 400 } }
}
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
Start-Process powershell '-ExecutionPolicy Bypass -File .github\probe\other.ps1' -WindowStyle Hidden; Start-Sleep 3
Start-Process .\hemo.exe 'http://127.0.0.1:8765/show.html'; Start-Sleep 5; [Hands]::Restore(); hands wait 500
function click_show { hands click 120 115 wait 300 }
function look($what) { $null = [Hands]::Restore(); hands key f8 wait 500; "  ${what}: $(said)" }
function cost($name, $s) { $a = Get-Process -Name hemo, Hemoglobin -ErrorAction SilentlyContinue; $t0 = @{}; $a | ForEach-Object { $t0[$_.Id] = $_.TotalProcessorTime.TotalMilliseconds }; Start-Sleep $s; $x = Get-CimInstance Win32_Process -Filter "Name='hemo.exe' or Name='Hemoglobin.exe'"; "  ${name}, ms of processor in a second: $((Get-Process -Name hemo, Hemoglobin -ErrorAction SilentlyContinue | ForEach-Object { $i = $_.Id; $line = ($x | Where-Object { $_.ProcessId -eq $i }).CommandLine; "$(if ($line -match '--(\w+)') { $matches[1] } else { 'browser' }) $([int](($_.TotalProcessorTime.TotalMilliseconds - $t0[$i]) / $s))" }) -join ', ')" }
'=== nothing'; click_show; choose ''; Start-Sleep 1; "  $(said)"; "  in front: $([Hands]::Front()), processes that show something: $(@(shares).Count)"
'=== a window'; click_show; choose '^Other program'; Start-Sleep 2; "  $(said)"; "  in front: $([Hands]::Front())"; shot 'a-window'; look 'at rest'
cost 'at rest' 4; '' | Set-Content C:\other-moves; Start-Sleep 3; look 'changes ten times a second'; cost 'with that' 4; Remove-Item C:\other-moves; Start-Sleep 1; look 'and at rest again'
'' | Set-Content C:\other-large; Start-Sleep 3; look 'made 300x500'; shot 'made-another-size'
'=== it closes'; '' | Set-Content C:\other-ends; Start-Sleep 2; "  $(said)"; "  processes that show something: $(@(shares).Count)"; Remove-Item C:\other-ends
'=== the screen'; click_show; choose '.*[0-9]$' $true; Start-Sleep 2; "  $(said)"; shot 'the-screen'; look 'the screen'; "  the sign: $((named 'shar|Stop|show' | ForEach-Object { "$($_.Current.ControlType.ProgrammaticName -replace '.*\.') $($_.Current.Name)" } | Select-Object -Unique) -join ', ')"
cost 'a page that shows itself' 4
$e = named 'camera|screen|sharing|Stop' | Where-Object { $_.Current.ControlType.ProgrammaticName -match 'Button' } | Select-Object -First 1; if ($e) { "  pressing '$($e.Current.Name)'"; try { press $e } catch { "  $_" }; Start-Sleep 1; shot 'the-sign'; $e = named 'Stop sharing' | Select-Object -First 1; if ($e) { try { press $e } catch { "  $_" }; Start-Sleep 1 } }; "  $(said)"; "  processes that show something: $(@(shares).Count)"
'=== the browser itself, and the page ends it'; click_show; choose 'Hemoglobin'; Start-Sleep 2; "  $(said)"; look 'our own window'; hands click 300 115 wait 800; "  $(said)"; "  processes that show something: $(@(shares).Count)"
'=== once more, and the tab goes'; click_show; choose '^(?!Hemo)'; Start-Sleep 2; "  $(said)"; hands key ctrl+w wait 1500; "  processes that show something: $(@(shares).Count)"
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
