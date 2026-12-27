mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms; using Microsoft.Win32;
public class Ear : Form {
    static Stopwatch t = Stopwatch.StartNew(); static List<string> said = new List<string>();
    protected override void WndProc(ref Message m) {
        if (m.Msg == 0x1A || m.Msg == 0x15 || m.Msg == 0x7E || m.Msg == 0x2E0 || m.Msg == 0x31A || m.Msg == 0x320 || m.Msg == 0x219) lock (said) said.Add(t.ElapsedMilliseconds + " " + m.Msg.ToString("x") + " w " + m.WParam.ToString("x") + " '" + (m.Msg == 0x1A && m.LParam != IntPtr.Zero ? Marshal.PtrToStringUni(m.LParam) : m.LParam.ToString("x")) + "' text " + Registry.GetValue("HKEY_CURRENT_USER\\Software\\Microsoft\\Accessibility", "TextScaleFactor", "none"));
        base.WndProc(ref m);
    }
    public static void Listen() { var th = new Thread(() => Application.Run(new Ear { Text = "Ear", Width = 200, Height = 100 })); th.SetApartmentState(ApartmentState.STA); th.IsBackground = true; th.Start(); }
    public static string Said() { lock (said) { var s = string.Join("\n    ", said); said.Clear(); return s; } }
}
'@
$n = 0; function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function away { Get-Process SystemSettings, ApplicationFrameHost -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 1 }
[Ear]::Listen(); Start-Sleep 2; $null = [Ear]::Said()
# "Make text bigger" as people do it: the slider and the button in the settings of Windows, and what that leaves in the registry.
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]
function find($type, $name) {
    $any = [System.Windows.Automation.Condition]::TrueCondition; $kind = New-Object System.Windows.Automation.PropertyCondition ($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::$type)
    foreach ($w in $A::RootElement.FindAll($S::Children, $any)) { if ($w.Current.Name -notmatch 'Settings') { continue }; foreach ($e in $w.FindAll($S::Descendants, $kind)) { if ($e.Current.Name -match $name) { return $e } } }
}
function bigger($percent) {
    Start-Process 'ms-settings:easeofaccess-display'; Start-Sleep 5; if (-not (find 'Slider' 'text|Text')) { Start-Process 'ms-settings:easeofaccess-textsize'; Start-Sleep 4 }
    $it = find 'Slider' 'text|Text'; if (-not $it) { '    no slider for text'; shot 'settings'; away; return }
    $it.GetCurrentPattern([System.Windows.Automation.RangeValuePattern]::Pattern).SetValue($percent); Start-Sleep 1; $k = find 'Button' '^Apply'; if ($k) { $k.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } else { '    no Apply' }
    Start-Sleep 5; shot "settings-$percent"; away
    "  Windows: TextScaleFactor $((Get-ItemProperty 'HKCU:\Software\Microsoft\Accessibility' -ErrorAction SilentlyContinue).TextScaleFactor)"
}
"--- a contrast theme"; Start-Process 'C:\Windows\Resources\Ease of Access Themes\hcblack.theme'; Start-Sleep 6; "    $([Ear]::Said())"
"--- none"; Start-Process 'C:\Windows\Resources\Themes\aero.theme'; Start-Sleep 6; away; "    $([Ear]::Said())"
foreach ($k in 150, 125, 100) { "--- text $k"; bigger $k; Start-Sleep 1; "    $([Ear]::Said())" }
"--- dark"; Set-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize AppsUseLightTheme 0; [Hands]::Changed(); Start-Sleep 2; "    $([Ear]::Said())"
exit 0
