# Contrast themes and "Make text bigger": what Chrome and Edge make of them, live and after a new start, and ours, if there is a build in next/.
$env:ONLY = 'ours'
$env:PART = 'contrast'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class L {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Contrast { public int size, flags; public IntPtr scheme; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool SystemParametersInfoW(int what, int a, ref Contrast c, int how); [DllImport("user32")] static extern uint GetSysColor(int i);
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  /// Windows lets a program do that only right after a key, and a terminal comes to the front by itself once Settings is gone, so it is put away.
  public static void Front(IntPtr w) { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } keybd_event(0x12, 0, 0, IntPtr.Zero); ShowWindow(w, 9); SetForegroundWindow(w); keybd_event(0x12, 0, 2, IntPtr.Zero); System.Threading.Thread.Sleep(600); } [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  [DllImport("user32")] public static extern uint GetDpiForWindow(IntPtr w); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how);
  public static string Says() { var c = new Contrast { size = 16 }; SystemParametersInfoW(0x42, 16, ref c, 0); var s = new StringBuilder("contrast flags " + c.flags.ToString("x") + " scheme '" + (c.scheme == IntPtr.Zero ? "" : Marshal.PtrToStringUni(c.scheme)) + "', colours");
    string[] n = { "window", "windowtext", "hotlight", "graytext", "highlight", "highlighttext", "3dface", "btntext" }; int[] i = { 5, 8, 26, 17, 13, 14, 15, 18 }; for (int k = 0; k < i.Length; k++) { uint v = GetSysColor(i[k]); s.AppendFormat(" {0}=#{1:x2}{2:x2}{3:x2}", n[k], v & 255, v >> 8 & 255, v >> 16 & 255); } return s.ToString(); }
}
"@
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$browsers = @(@('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe', 'Chrome_WidgetWin_1'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe', 'Chrome_WidgetWin_1'))
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; $browsers += , @('ours', "$PWD\hemo.exe", 'Hemoglobin') }
if ($env:ONLY) { $browsers = @($browsers | Where-Object { $_[0] -match $env:ONLY }) }
function said { $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8); $all | Select-Object -Skip $from | ForEach-Object { "    $_" }; $script:from = $all.Count }
$open = @{}
function opens($b) { $a = if ($b[0] -eq 'ours') { "http://127.0.0.1:8765/looks.html?$($b[0])" } else { "--user-data-dir=$env:TEMP\looks-$($b[0]) --no-first-run --no-default-browser-check --window-position=40,20 --window-size=900,680 http://127.0.0.1:8765/looks.html?$($b[0])" }; $open[$b[0]] = Start-Process $b[1] $a -PassThru; Start-Sleep 7 }
function ends($b) { if ($b[0] -eq 'ours') { Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force } else { Get-Process chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force }; Start-Sleep 1 }
function away { Get-Process SystemSettings, ApplicationFrameHost -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 1 }
function theme($path) { Start-Process $path; Start-Sleep 6; away; "  Windows: $([L]::Says())" }
# Our own window: a second tab, the menu, what the address offers, the find bar, the settings and tabs at the side.
function window($t) {
    [L]::Front([L]::FindWindowW('Hemoglobin', $null)); $hands = { param($a) [Hands]::Do($a) }
    & $hands @('key', 'ctrl+t', 'wait', '900'); shot "ours-$t-new"; & $hands @('type', 'lo', 'wait', '700', 'key', 'down', 'wait', '300'); shot "ours-$t-typed"; & $hands @('key', 'escape', 'key', 'escape', 'key', 'alt+f', 'wait', '700', 'key', 'down', 'wait', '300'); shot "ours-$t-menu"
    & $hands @('key', 'escape', 'key', 'ctrl+,', 'wait', '1000'); shot "ours-$t-settings"; & $hands @('key', 'ctrl+w', 'wait', '400', 'key', 'ctrl+w', 'wait', '500', 'key', 'ctrl+f', 'type', 'i', 'wait', '600'); shot "ours-$t-find"; & $hands @('key', 'escape', 'key', 'ctrl+shift+s', 'wait', '900'); shot "ours-$t-side"; & $hands @('key', 'ctrl+shift+s', 'wait', '700')
}
$eases = 'C:\Windows\Resources\Ease of Access Themes'; "themes: $((Get-ChildItem $eases).Name -join ' ')"
if ($env:PART -ne 'text') { foreach ($b in $browsers) {
    "=== $($b[0]) $(if ($b[0] -eq 'ours') { & $b[1] --version } else { (Get-Item $b[1]).VersionInfo.ProductVersion })"
    "--- as usual: $([L]::Says())"; opens $b; said; shot "$($b[0])-usual"
    foreach ($t in 'hcblack', 'hcwhite', 'hc1') { "--- $t while it runs"; theme "$eases\$t.theme"; Start-Sleep 1; said; shot "$($b[0])-$t"; if ($b[0] -eq 'ours') { window $t } }
    '--- none again'; theme 'C:\Windows\Resources\Themes\aero.theme'; said; shot "$($b[0])-again"
    ends $b; '--- hcblack before it starts'; theme "$eases\hcblack.theme"; opens $b; said; shot "$($b[0])-hcblack-start"; ends $b; theme 'C:\Windows\Resources\Themes\aero.theme'; said
} }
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
if ($env:PART -ne 'contrast') { foreach ($b in $browsers) {
    "=== $($b[0]): text"; opens $b; shot "$($b[0])-text-100"; said; '--- 150 % while it runs'; bigger 150; $w = [L]::FindWindowW($b[2], $null); "  dpi of its window: $([L]::GetDpiForWindow($w))"; [L]::SetForegroundWindow($w) | Out-Null; [Hands]::Do(@('wait', '500')); said; shot "$($b[0])-text-150"
    ends $b; '--- 150 % before it starts'; opens $b; said; shot "$($b[0])-text-150-start"; ends $b; '--- 100 % again'; bigger 100; said
} }
Stop-Process $server -Force
exit 0
