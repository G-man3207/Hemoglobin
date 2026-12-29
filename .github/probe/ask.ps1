# Windows' own window that asks where a file shall go (choose_place in user32/exchange.blood): does it come with the folder and the name, does a new name get the ending, does it ask before a file is replaced, and is the path right that comes of it? Needs a build in which choosing files opens it, and the title of our window says the path: the try of win-save, or with ONLY=real one whose settings ask where to save.
mkdir out, 'C:\Hier speichern' -Force | Out-Null; 'old' | Set-Content 'C:\Hier speichern\there.txt'
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class D { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder s, int n); [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  public static string Title(string kind) { var w = FindWindowW(kind, null); if (w == IntPtr.Zero) return null; var s = new StringBuilder(600); GetWindowTextW(w, s, 600); return s.ToString(); } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $A = [System.Windows.Automation.AutomationElement]
$server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
Start-Process .\hemo.exe 'http://127.0.0.1:8765/save.html'; Start-Sleep 7; [Hands]::Restore(); Start-Sleep 1; [Hands]::Shot("$PWD\out\0.png")
# Everything in that window with a name or a value that says something.
function look { $w = $A::RootElement.FindFirst('Children', [System.Windows.Automation.PropertyCondition]::new($A::ClassNameProperty, '#32770')); if (-not $w) { $w = $A::RootElement.FindFirst('Descendants', [System.Windows.Automation.PropertyCondition]::new($A::ClassNameProperty, '#32770')) }; if (-not $w) { return 'no such window' }
  $all = @("'$($w.Current.Name)'"); foreach ($e in $w.FindAll('Descendants', [System.Windows.Automation.OrCondition]::new([System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::ComboBox), [System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::Button)))) { $v = ''; try { $v = $e.GetCurrentPattern([System.Windows.Automation.ValuePattern]::Pattern).Current.Value } catch { }; if ($e.Current.Name -match 'name|type|Save|Cancel|Yes|No') { $all += "$($e.Current.Name)$(if ($v) { "=$v" })" } }
  $f = @($w.FindAll('Descendants', [System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::ToolBar)) | ForEach-Object { $_.Current.Name } | Where-Object { $_ -match '^Address' }); ($all + $f) -join ' | ' }
$n = 0; function saves($what, $y) { hands click 300 $y; foreach ($i in 1..20) { Start-Sleep -Milliseconds 300; if ([D]::Title('#32770') -ne $null) { break } }; Start-Sleep 1; $script:n++; [Hands]::Shot("$PWD\out\$($script:n)-$what.png"); "$what`: $(look)" }
function says { Start-Sleep 1; "  $([Hands]::Title())" }
$top = 90 + 50; function keys($k) { [System.Windows.Forms.SendKeys]::SendWait($k); Start-Sleep -Milliseconds 700 }
saves 'a PDF' $top; keys '{ENTER}'; says
saves 'another name without an ending' $top; keys '^a'; keys 'short'; keys '{ENTER}'; says
saves 'a file that is there' ($top + 240); keys '^a'; keys 'there.txt'; keys '{ENTER}'; [Hands]::Shot("$PWD\out\replace.png"); "  then: $(look)"; keys '%n'; "  after No: $(look)"; keys '{ENTER}'; keys '%y'; says
saves 'an ending of ten letters' ($top + 120); keys '^a'; keys 'other'; keys '{ENTER}'; says
saves 'no ending' ($top + 240); keys '{ENTER}'; says
saves 'not wanted' $top; keys '{ESC}'; says
hands click 300 ($top + 300) wait 500; "it still answers: $([Hands]::Title()); there: $((Get-ChildItem 'C:\Hier speichern').Name -join ', ')"; [Hands]::Shot("$PWD\out\end.png")
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
