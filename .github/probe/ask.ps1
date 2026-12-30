# F6 from the page to the address, to the tabs and back into the page, as people without a mouse go round the window: what has the keyboard after each key, as Windows tells it to screen readers, in old/ (0.7.1) and next/, twice each. The picture shows whether the mark around it is there, too.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes, WindowsBase; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Z { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
$A = [System.Windows.Automation.AutomationElement]; $server = Start-Process python ".github\probe\serve.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [Z]::Hide(); "$((Get-CimInstance Win32_OperatingSystem).Caption)"
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function focus { try { $f = $A::FocusedElement; "$($f.Current.ControlType.ProgrammaticName -replace 'ControlType.', '') '$($f.Current.Name)'" } catch { "nothing ($($_.Exception.Message))" } }
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "${x}: $(& "p-$x\hemo.exe" --version)" }
$steps = @('Tab', 'tab'), @('F6', 'f6'), @('F6', 'f6'), @('F6', 'f6'), @('Tab', 'tab'), @('Tab', 'tab'), @('F6', 'f6'), @('F6', 'f6'), @('Tab', 'tab'), @('F6', 'f6'), @('Shift+F6', 'shift+f6'), @('Shift+F6', 'shift+f6'), @('Shift+F6', 'shift+f6'), @('Shift+Tab', 'shift+tab'), @('Ctrl+L', 'ctrl+l'), @('Escape', 'escape'), @('Escape', 'escape'), @('Tab', 'tab')
foreach ($round in 1, 2) { $all = @{}; foreach ($x in 'old', 'next') {
  $data = "$PWD\d-$x-$round"; mkdir $data -Force | Out-Null; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = $data; $p = Start-Process "$PWD\p-$x\hemo.exe" 'http://127.0.0.1:8765/menu.html' -PassThru; $env:LOCALAPPDATA = $was
  foreach ($i in 1..100) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 100 }; Start-Sleep 4; [Z]::Hide(); [Hands]::Restore(); $null = $A::FocusedElement; Start-Sleep 2
  $said = @(); $n = 0; foreach ($s in $steps) { $n++; try { hands key $s[1] wait 700 } catch { [Z]::Hide(); [Hands]::Restore(); Start-Sleep 1; hands key $s[1] wait 700 }; $said += "$($s[0]) -> $(focus)"; if ($round -eq 1) { [Hands]::Shot("$PWD\out\$x-$('{0:00}' -f $n)-$($s[1]).png") } }
  $all[$x] = $said; Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
  "=== round ${round}: 0.7.1 | next"; foreach ($i in 0..($steps.Count - 1)) { '  {0} {1,-62} | {2}' -f $(if ($all.old[$i] -eq $all.next[$i]) { 'same ' } else { 'OTHER' }), $all.old[$i], $all.next[$i] } }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
