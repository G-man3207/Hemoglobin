# A picture of a page (Ctrl+Alt+S) and "Save as PDF" out of the sheets of Ctrl+P: where they go, twice each, without and with "Ask where to save each file" (then in Windows' own window: Enter, another name, another folder, Escape), what the window says and what stands in its list. old/ (if it is there) beside next/.
mkdir out, 'C:\Hier speichern' -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class D { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder s, int n); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  /// The question that shows, or none. The Windows of 2025 at GitHub has one of its own open all the time.
  public static IntPtr Asked() { var o = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(300); GetClassNameW(w, t, 300); if (t.ToString() != "#32770" || !IsWindowVisible(w)) return true; GetWindowTextW(w, t, 300); if (t.ToString() == "System Properties") return true; o = w; return false; }, IntPtr.Zero); return o; }
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $A = [System.Windows.Automation.AutomationElement]; $any = [System.Windows.Automation.Condition]::TrueCondition
$server = Start-Process python '.github\probe\files.py' -PassThru -WindowStyle Hidden; Start-Sleep 2; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; [D]::Hide()
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; $folders = "$env:USERPROFILE\Downloads", [Environment]::GetFolderPath('MyPictures'), $env:USERPROFILE, 'C:\Hier speichern'; $folders | ForEach-Object { mkdir $_ -Force | Out-Null }; $home0 = @(Get-ChildItem $env:USERPROFILE -File | ForEach-Object { $_.Name })
function ours { $A::RootElement.FindFirst('Children', (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function texts($like) { $w = ours; if (-not $w) { return 'no window' }; @($w.FindAll('Descendants', $any) | ForEach-Object { try { $_.Current.Name } catch { } } | Where-Object { $_ -match $like } | Select-Object -Unique) -join ' | ' }
function press($name) { foreach ($i in 1..30) { $w = ours; if ($w) { foreach ($e in $w.FindAll('Descendants', (New-Object System.Windows.Automation.PropertyCondition $A::NameProperty, $name))) { try { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); return } catch { } } }; Start-Sleep -Milliseconds 300 }; "    no '$name' to press" }
function look { $h = [D]::Asked(); if ($h -eq [IntPtr]::Zero) { return 'NO QUESTION' }; $w = $A::FromHandle($h)
  $all = @("'$($w.Current.Name)'"); foreach ($e in $w.FindAll('Descendants', (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::ComboBox)))) { $v = ''; try { $v = $e.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).Current.Value } catch { }; if ($e.Current.Name -match 'name|type') { $all += "$($e.Current.Name)$(if ($v) { "=$v" })" } }
  $f = @($w.FindAll('Descendants', (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::ToolBar))) | ForEach-Object { $_.Current.Name } | Where-Object { $_ -match '^Address' }); ($all + $f) -join ' | ' }
function keys($k) { [System.Windows.Forms.SendKeys]::SendWait($k); Start-Sleep -Milliseconds 700 }
# What each file is, by its first bytes, and whether Windows takes it for one from the web.
function kind($f) { $b = [IO.File]::ReadAllBytes($f.FullName); $k = if ($b.Length -gt 24 -and $b[1] -eq 0x50 -and $b[2] -eq 0x4E) { "PNG $($b[16] * 16777216 + $b[17] * 65536 + $b[18] * 256 + $b[19])x$($b[20] * 16777216 + $b[21] * 65536 + $b[22] * 256 + $b[23])" } elseif ($b.Length -gt 4 -and $b[0] -eq 0x25 -and $b[1] -eq 0x50) { "PDF $([regex]::Matches([Text.Encoding]::GetEncoding(28591).GetString($b), '/Type\s*/Page[^s]').Count) sheets" } else { "$($b.Length) bytes of something" }; "$($f.Name) ($k$(if (Get-Item $f.FullName -Stream Zone.Identifier -ErrorAction SilentlyContinue) { ', from the web' }))" }
function disk { foreach ($d in $folders) { $all = @(Get-ChildItem $d -File | Where-Object { $_.Name -ne 'desktop.ini' -and ($d -ne $env:USERPROFILE -or $home0 -notcontains $_.Name) } | Sort-Object LastWriteTime | ForEach-Object { kind $_ }); if ($all) { "    ${d}: $($all -join ', ')" } } }
function clear_disk { foreach ($d in $folders) { Get-ChildItem $d -File | Where-Object { $_.Extension -match '\.(png|pdf|part)$' } | Remove-Item -Force } }
$n = 0; function shot($what) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$what.png") }
function comes($what) { foreach ($i in 1..25) { Start-Sleep -Milliseconds 300; if ([D]::Asked() -ne [IntPtr]::Zero) { break } }; Start-Sleep 1; shot $what; "  $what`: $(look)" }
foreach ($x in 'old', 'next') {
  $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { continue }; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"
  foreach ($asks in $false, $true) { "=== ${x}: $(& "p-$x\hemo.exe" --version), $(if ($asks) { 'and it asks where to save' } else { 'as it comes' })"; clear_disk
    $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\k-$x-$asks"; $own = "$env:LOCALAPPDATA\Hemoglobin\Profiles\default"; mkdir $own -Force | Out-Null; if ($asks) { [IO.File]::WriteAllText("$own\ask-save", "on`n") }; Start-Process ".\p-$x\hemo.exe" 'http://127.0.0.1:8765/'; $env:LOCALAPPDATA = $was; Start-Sleep 6; [Hands]::Restore(); Start-Sleep 1
    if (-not $asks) {
      foreach ($k in 1, 2) { hands key ctrl+alt+s wait 2500; "  a picture: $(texts 'Saved |could not')"; if ($k -eq 1) { shot "$x-picture" } }; disk
      foreach ($k in 1, 2) { hands key ctrl+p wait 3000; press 'Save as PDF'; Start-Sleep 2; "  a PDF: $(texts 'Saved |could not')"; if ($k -eq 1) { shot "$x-pdf" } }; disk
    } else {
      hands key ctrl+alt+s; comes 'a picture'; keys '{ENTER}'; Start-Sleep 2; "    then: $(texts 'Saved |could not')"; disk
      hands key ctrl+alt+s; comes 'another name'; keys '^a'; keys 'mein bild'; keys '{ENTER}'; Start-Sleep 2; disk
      hands key ctrl+alt+s; comes 'not wanted'; keys '{ESC}'; Start-Sleep 2; "    then: $(texts 'Saved |could not')"; disk
      hands key ctrl+p wait 3000; press 'Save as PDF'; comes 'a PDF'; keys '{ENTER}'; Start-Sleep 2; "    then: $(texts 'Saved |could not')"; disk
      hands key ctrl+p wait 3000; press 'Save as PDF'; comes 'another folder'; keys '^a'; keys 'C:\Hier speichern\blatt'; keys '{ENTER}'; Start-Sleep 2; disk
      hands key ctrl+p wait 3000; press 'Save as PDF'; comes 'a PDF not wanted'; keys '{ESC}'; Start-Sleep 2; "    then: $(texts 'Saved |could not')"; disk
    }
    hands key ctrl+j wait 1500; shot "$x-$asks-list"; "  in its list: $(texts '\.(png|pdf)')"; hands key escape; "  tabs at the end: $(@($(ours).FindAll('Descendants', (New-Object System.Windows.Automation.PropertyCondition $A::ControlTypeProperty, ([System.Windows.Automation.ControlType]::TabItem))) | ForEach-Object { $_.Current.Name }) -join ' | '); it still answers: $([Hands]::Title())"
    Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
Stop-Process $server -Force; exit 0
