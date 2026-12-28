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
foreach ($whose in 'own', 'of another process') {
  $form = New-Object System.Windows.Forms.Form; $form.Text = 'Asks'; $form.Show(); [Pick]::Rest(500)
  $w = if ($whose -eq 'own') { $form.Handle } else { [Pick]::FindWindowW('Notepad', $null) }
  "  with a window ${whose}: $([Pick]::Begin($w))"; [Pick]::Rest(3500); shot "picker-$($whose.Substring(0, 3))"; "  status $([Pick]::Status()); windows: $(windows)"
  $A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]
  $p = $A::RootElement.FindAll($S::Children, [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { $_.Current.ClassName -match 'ApplicationFrameWindow|CoreWindow|Picker' -or $_.Current.Name -match 'Choose|capture' } | Select-Object -First 1
  if ($p) { foreach ($e in $p.FindAll($S::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) { "    $($e.Current.ControlType.ProgrammaticName -replace '.*\.') '$($e.Current.Name)' $($e.Current.AutomationId) $([int]$e.Current.BoundingRectangle.X),$([int]$e.Current.BoundingRectangle.Y)" } }
  [System.Windows.Forms.SendKeys]::SendWait('{TAB}'); [Pick]::Rest(300); [System.Windows.Forms.SendKeys]::SendWait('{RIGHT}'); [Pick]::Rest(300); [System.Windows.Forms.SendKeys]::SendWait(' '); [Pick]::Rest(500); shot 'chosen'; [System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); [Pick]::Rest(1500); shot 'after'
  "  status $([Pick]::Status())"; if ([Pick]::Status() -ne 0) { "  $([Pick]::End())" } else { [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); [Pick]::Rest(1000); "  after Escape $([Pick]::Status())" }
  $form.Close()
}
exit 0
