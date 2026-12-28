# Showing others a window or the screen: whether the picker of Windows is there, how it looks, what comes of it, and the numbers of its interfaces.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
'=== what is there'
"  $((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-CimInstance Win32_OperatingSystem).Version)"
"  packages: $((Get-AppxPackage -AllUsers *CapturePicker* | ForEach-Object { $_.PackageFullName }) -join ', '); folder: $(Test-Path C:\Windows\SystemApps\Microsoft.Windows.CapturePicker_cw5n1h2txyewy)"
try { "  supported: $([Windows.Graphics.Capture.GraphicsCaptureSession, Windows.Graphics.Capture, ContentType = WindowsRuntime]::IsSupported())" } catch { "  $_" }
'=== the numbers of the interfaces'
$k = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\Include' -Directory | Where-Object { Test-Path "$($_.FullName)\winrt\windows.graphics.capture.h" } | Sort-Object Name | Select-Object -Last 1
"  $($k.Name)"
foreach ($name in 'windows.graphics.capture.h', 'windows.graphics.capture.interop.h', 'windows.graphics.directx.direct3d11.interop.h', 'windows.graphics.directx.direct3d11.h', 'd3d11.h', 'shobjidl_core.h') {
  $h = Get-ChildItem $k.FullName -Recurse -Filter $name | Select-Object -First 1 -ExpandProperty FullName; if (-not $h) { "  no $name"; continue }
  $t = [IO.File]::ReadAllText($h); "--- $(Split-Path $h -Leaf)"
  foreach ($m in [regex]::Matches($t, '(?s)MIDL_INTERFACE\("([0-9a-fA-F-]+)"\)\s*(\w+) : public (\w+)\s*\{(.*?)\n\s*\};')) {
    $name = $m.Groups[2].Value
    if ($name -notmatch 'Capture|IDirect3D|^ID3D11(Device|DeviceContext|Texture2D|Resource)$|IInitializeWithWindow|Dxgi') { continue }
    $methods = [regex]::Matches($m.Groups[4].Value, 'virtual\s+(?:/\*.*?\*/\s*)?[\w ]*?(\w+)\s*\(') | ForEach-Object { $_.Groups[1].Value }
    "  $name $($m.Groups[1].Value) : $($m.Groups[3].Value) { $($methods -join ', ') }"
  }
  foreach ($m in [regex]::Matches($t, '(?m)^.*(?:TypedEventHandler|IAsyncOperation)[^\n]*GraphicsCaptureItem[^\n]*$')) { if ($m.Value -match 'MIDL_INTERFACE|DECLSPEC_UUID|struct') { "  $($m.Value.Trim().Substring(0, [Math]::Min(260, $m.Value.Trim().Length)))" } }
  foreach ($m in [regex]::Matches($t, '(?s)struct (?:__declspec\(uuid\(|DECLSPEC_UUID\()"([0-9a-fA-F-]+)"\)+\s*(\w+)<(.{0,200}?)>\s*:')) { "  $($m.Groups[2].Value)<$($m.Groups[3].Value -replace '\s+', ' ')> $($m.Groups[1].Value)" }
}
'=== the picker'
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @"
using System; using System.Runtime.InteropServices; using System.Windows.Forms; using System.Threading;
public static class Pick {
  [DllImport("combase")] static extern int RoActivateInstance(IntPtr name, out IntPtr o);
  [DllImport("combase", CharSet = CharSet.Unicode)] static extern int WindowsCreateString(string s, int n, out IntPtr h);
  [DllImport("combase")] static extern IntPtr WindowsGetStringRawBuffer(IntPtr h, out int n);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int One(IntPtr me, IntPtr a);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Out(IntPtr me, out IntPtr a);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Num(IntPtr me, out int a);
  [UnmanagedFunctionPointer(CallingConvention.StdCall)] delegate int Big(IntPtr me, out long a);
  static T At<T>(IntPtr o, int k) where T : class { return Marshal.GetDelegateForFunctionPointer(Marshal.ReadIntPtr(Marshal.ReadIntPtr(o), k * IntPtr.Size), typeof(T)) as T; }
  static IntPtr As(IntPtr o, string id) { var g = new Guid(id); IntPtr x; int r = Marshal.QueryInterface(o, ref g, out x); if (r != 0) throw new Exception("no " + id + ": " + r.ToString("x")); return x; }
  static IntPtr op, info;
  public static string Begin(IntPtr window) {
    IntPtr name, o; WindowsCreateString("Windows.Graphics.Capture.GraphicsCapturePicker", 46, out name); int r = RoActivateInstance(name, out o); if (r != 0) return "no picker: " + r.ToString("x");
    r = At<One>(As(o, "3E68D4BD-7135-4D10-8018-9FB6D9F33FA1"), 3)(As(o, "3E68D4BD-7135-4D10-8018-9FB6D9F33FA1"), window); string s = "window given: " + r.ToString("x");
    r = At<Out>(o, 6)(o, out op); s += ", asked: " + r.ToString("x"); if (r != 0) return s; info = As(op, "00000036-0000-0000-C000-000000000046"); return s;
  }
  public static int Status() { int s; At<Num>(info, 7)(info, out s); return s; }
  public static string End() { int e; At<Num>(info, 8)(info, out e); IntPtr item; int r = At<Out>(op, 8)(op, out item); if (item == IntPtr.Zero) return "nothing: " + r.ToString("x") + " " + e.ToString("x"); IntPtr t; At<Out>(item, 6)(item, out t); int n; string name = Marshal.PtrToStringUni(WindowsGetStringRawBuffer(t, out n)); long z; At<Big>(item, 7)(item, out z); return "'" + name + "' " + (int)z + "x" + (int)(z >> 32); }
  public static void Rest(int ms) { var until = DateTime.Now.AddMilliseconds(ms); do { Application.DoEvents(); Thread.Sleep(5); } while (DateTime.Now < until); }
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t);
}
"@
Start-Process notepad; Start-Sleep 3
function windows { $A = [System.Windows.Automation.AutomationElement]; ($A::RootElement.FindAll([System.Windows.Automation.TreeScope]::Children, [System.Windows.Automation.Condition]::TrueCondition) | ForEach-Object { "$($_.Current.ClassName) '$($_.Current.Name)' $($_.Current.ProcessId)" }) -join '; ' }
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition
function picker { $A::RootElement.FindAll($S::Children, $any) | Where-Object { $_.Current.Name -match '^Capture with' } | Select-Object -First 1 }
function part($p, $id) { $p.FindFirst($S::Descendants, (New-Object System.Windows.Automation.PropertyCondition $A::AutomationIdProperty, $id)) }
function item($p, $name) { $p.FindAll($S::Descendants, $any) | Where-Object { $_.Current.ControlType -eq [System.Windows.Automation.ControlType]::ListItem -and $_.Current.Name -match $name } | Select-Object -First 1 }
foreach ($how in 'never shown', 'shown, but clear', 'shown, but clear, for a screen', 'never shown, for a screen') {
  $form = New-Object System.Windows.Forms.Form; $form.Text = 'Hemoglobin'; $w = $form.Handle; $form.StartPosition = 'Manual'; $form.Location = '300,200'
  if ($how -match '^shown') { $form.ShowInTaskbar = $false; $form.FormBorderStyle = 'None'; $form.Opacity = 0; $form.Show() }
  # Somebody else has the keyboard, as the window of the browser would.
  [Hands]::Do(@('wait', 100)); [Pick]::Rest(300)
  "--- ${how}: $([Pick]::Begin($form.Handle))"; [Pick]::Rest(3500); shot "asks"; $p = picker; "  status $([Pick]::Status()), in front: $([Hands]::Front())"
  if (-not $p) { '  no picker'; "  $([Pick]::End())"; $form.Close(); continue }
  if ($how -match 'screen') { $c = part $p 'ItemFilterComboBox'; $c.GetCurrentPattern([System.Windows.Automation.ExpandCollapsePattern]::Pattern).Expand(); [Pick]::Rest(700); "  kinds: $(($c.FindAll($S::Descendants, $any) | Where-Object { $_.Current.ControlType -eq [System.Windows.Automation.ControlType]::ListItem } | ForEach-Object { $_.Current.Name }) -join ', ')"; $x = $c.FindAll($S::Children, $any) | Where-Object { $_.Current.Name -match 'screen|display' } | Select-Object -First 1; if ($x) { $x.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select() }; [Pick]::Rest(1500); shot 'screens' }
  $x = if ($how -match 'screen') { item $p 'Display|Screen [0-9]|DISPLAY' } else { item $p 'Notepad' }
  "  items: $(($p.FindAll($S::Descendants, $any) | Where-Object { $_.Current.ControlType -eq [System.Windows.Automation.ControlType]::ListItem } | ForEach-Object { $_.Current.Name }) -join ' | ')"
  if ($x) { $x.GetCurrentPattern([System.Windows.Automation.SelectionItemPattern]::Pattern).Select(); [Pick]::Rest(500) }; shot 'chosen'
  try { (part $p 'AcceptButton').GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { "  $_" }; [Pick]::Rest(1500)
  "  status $([Pick]::Status()): $(if ([Pick]::Status() -ne 0) { [Pick]::End() })"; shot 'after'; $form.Close(); [Pick]::Rest(500)
}
exit 0
