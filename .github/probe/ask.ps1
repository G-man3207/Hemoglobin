# "Ask where to save each file" (Settings, Downloads) with Windows' own window: the name that it offers, Enter, another name, another folder, one that is there, Escape, a slow file while the question stands there, and Ctrl+S. What is on the disk after each.
mkdir out, 'C:\Hier speichern' -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class D { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder s, int n); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  /// The question that shows, or none. The Windows of 2025 at GitHub has one of its own open all the time.
  public static IntPtr Asked() { var o = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(300); GetClassNameW(w, t, 300); if (t.ToString() != "#32770" || !IsWindowVisible(w)) return true; GetWindowTextW(w, t, 300); if (t.ToString() == "System Properties") return true; o = w; return false; }, IntPtr.Zero); return o; }
  public static string Title(string kind) { var w = FindWindowW(kind, null); if (w == IntPtr.Zero) return null; var s = new StringBuilder(600); GetWindowTextW(w, s, 600); return s.ToString(); }
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $A = [System.Windows.Automation.AutomationElement]
$server = Start-Process python '.github\probe\files.py' -PassThru -WindowStyle Hidden; Start-Sleep 2; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; [D]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
$own = "$env:LOCALAPPDATA\Hemoglobin\Profiles\default"; mkdir $own -Force | Out-Null; [IO.File]::WriteAllText("$own\ask-save", "on`n"); $down = "$env:USERPROFILE\Downloads"; mkdir $down -Force | Out-Null; 'the old one' | Set-Content "$down\there.txt"; Get-ChildItem $down | ForEach-Object { "there before: $($_.Name)" }
Start-Process .\hemo.exe 'http://127.0.0.1:8765/'; Start-Sleep 7; [Hands]::Restore(); Start-Sleep 1; [Hands]::Shot("$PWD\out\0.png")
function look { $h = [D]::Asked(); if ($h -eq [IntPtr]::Zero) { return 'no such window' }; $w = $A::FromHandle($h)
  $all = @("'$($w.Current.Name)'"); foreach ($e in $w.FindAll('Descendants', [System.Windows.Automation.OrCondition]::new([System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::ComboBox), [System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)))) { $v = ''; try { $v = $e.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).Current.Value } catch { }; if ($e.Current.Name -match 'name|type|Save|Cancel|Yes|No') { $all += "$($e.Current.Name)$(if ($v) { "=$v" })" } }
  $f = @($w.FindAll('Descendants', [System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::ToolBar)) | ForEach-Object { $_.Current.Name } | Where-Object { $_ -match '^Address' }); ($all + $f) -join ' | ' }
$n = 0; $top = 90; function shot($what) { $script:n++; [Hands]::Shot("$PWD\out\$($script:n)-$what.png") }
function comes($what) { foreach ($i in 1..25) { Start-Sleep -Milliseconds 300; if ([D]::Asked() -ne [IntPtr]::Zero) { break } }; Start-Sleep 1; shot $what; "=== $what`: $(look)" }
function keys($k) { [System.Windows.Forms.SendKeys]::SendWait($k); Start-Sleep -Milliseconds 700 }
function disk { foreach ($d in $down, 'C:\Hier speichern') { "    $d`: $((Get-ChildItem $d -File | ForEach-Object { "$($_.Name) ($($_.Length)$(if ($_.Length -lt 100) { ' ' + (Get-Content $_.FullName -Raw).Trim() }))" }) -join ', ')" } }
hands click 200 ($top + 25); comes 'by a script'; keys '{ENTER}'; Start-Sleep 2; shot 'after it'; disk
hands click 200 ($top + 25); comes 'another name'; keys '^a'; keys 'anders'; keys '{ENTER}'; Start-Sleep 2; disk
hands click 200 ($top + 145); comes 'another folder'; keys '^a'; keys 'C:\Hier speichern\obst'; keys '{ENTER}'; Start-Sleep 2; disk
hands click 200 ($top + 205); comes 'without a name'; keys '{ENTER}'; Start-Sleep 2; disk
hands click 200 ($top + 265); comes 'one that is there'; keys '{ENTER}'; "  then: $(look)"; keys '%y'; Start-Sleep 2; disk
hands click 200 ($top + 145); comes 'not wanted'; keys '{ESC}'; Start-Sleep 2; shot 'after escape'; disk
hands click 200 ($top + 85); comes 'slow, asked while it comes'; disk; keys '{ENTER}'; Start-Sleep 1; shot 'slow goes on'; disk; Start-Sleep 9; disk
hands click 200 ($top + 85); comes 'slow, answered when it is there'; Start-Sleep 10; disk; keys '^a'; keys 'late'; keys '{ENTER}'; Start-Sleep 2; disk
hands click 200 ($top + 25) wait 300; comes 'first of two'; [Hands]::Do(@('click', 200, ($top + 145))); Start-Sleep 1; "  a click beside it meanwhile: $(look)"; keys '{ENTER}'; Start-Sleep 2; "  then: $(look)"; disk
hands click 300 ($top + 420) key ctrl+s; comes 'ctrl+s'; keys '{ENTER}'; Start-Sleep 3; disk
hands key ctrl+j wait 1500; shot 'the list'; hands key escape; "it still answers: $([Hands]::Title())"
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
