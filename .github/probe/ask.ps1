# The keyboard on the screen of Windows 11 by its own call, InputPane.TryShow, from a bare window: does that go by the user's setting, by the kind of field, and does Windows move the window? And Edge under each setting.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class T {
  [StructLayout(LayoutKind.Sequential)] public struct Box { public int l, t, r, b; }
  [ComImport, Guid("5752238b-24f0-495a-82f1-2fd593056796"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IPane { [PreserveSig] int Advise(IntPtr w, IntPtr h, out int c); [PreserveSig] int AdviseWindow(IntPtr w, IntPtr h, out int c); [PreserveSig] int Unadvise(int c); [PreserveSig] int Location(out Box r); }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
  [DllImport("user32")] static extern bool InitializeTouchInjection(uint most, uint shows); [DllImport("user32", SetLastError = true)] static extern bool InjectTouchInput(uint count, byte[] all); [DllImport("user32")] static extern int GetSystemMetrics(int i); [DllImport("user32")] static extern IntPtr SetThreadDpiAwarenessContext(IntPtr c);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  static IPane pane; static bool ready;
  /// Where the keyboard on the screen is, or nothing.
  public static string Where() { try { if (pane == null) pane = (IPane)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("d5120aa3-46ba-44c5-822d-ca8092c1fc72"))); Box r; int e = pane.Location(out r); return e != 0 ? "error " + e.ToString("x") : r.b == r.t ? "no keyboard" : "KEYBOARD at " + r.l + "," + r.t + " to " + r.r + "," + r.b; } catch (Exception e) { return e.Message; } }
  public static string Kind() { return "touch " + GetSystemMetrics(94).ToString("x") + ", fingers " + GetSystemMetrics(95) + ", tablet mode " + (GetSystemMetrics(0x2003) == 0); }
  /// A finger on this point of the screen.
  public static string Tap(int x, int y) { SetThreadDpiAwarenessContext((IntPtr)(-4)); if (!ready) ready = InitializeTouchInjection(10, 1); var said = "";
    for (int k = 0; k <= 4; k++) { var all = new byte[144]; Action<int, int> put = (at, v) => BitConverter.GetBytes(v).CopyTo(all, at); put(0, 2); put(12, k == 0 ? 0x10006 : k == 4 ? 0x40000 : 0x20006); put(32, x); put(36, y); put(100, 1); put(104, x - 2); put(108, y - 2); put(112, x + 2); put(116, y + 2); if (!InjectTouchInput(1, all)) said += " no finger: " + Marshal.GetLastWin32Error(); Thread.Sleep(16); } return said; }
}
"@
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @"
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Threading; using System.Windows.Forms;
[ComImport, Guid("75CF2C57-9195-4931-8332-F0B409E916AF"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IInterop { void a(); void b(); void c(); [PreserveSig] int ForWindow(IntPtr w, ref Guid i, [MarshalAs(UnmanagedType.IUnknown)] out object pane); }
[ComImport, Guid("8A6B3F26-7090-4793-944C-C3F2CDE26276"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IPane2 { void a(); void b(); void c(); [PreserveSig] int TryShow(out byte done); [PreserveSig] int TryHide(out byte done); }
[ComImport, Guid("5752238b-24f0-495a-82f1-2fd593056796"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IPlace { void a(); void b(); void c(); [PreserveSig] int Location(out Box4 r); }
[StructLayout(LayoutKind.Sequential)] public struct Box4 { public int l, t, r, b; }
public class Bare : Form {
  static IPlace place; static bool IsThere() { if (place == null) place = (IPlace)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("d5120aa3-46ba-44c5-822d-ca8092c1fc72"))); Box4 r; return place.Location(out r) == 0 && r.b > r.t; }
  [DllImport("combase")] static extern int RoGetActivationFactory(IntPtr name, ref Guid i, [MarshalAs(UnmanagedType.IUnknown)] out object f); [DllImport("combase", CharSet = CharSet.Unicode)] static extern int WindowsCreateString(string s, int n, out IntPtr h);
  [DllImport("msctf")] static extern int SetInputScope(IntPtr w, int scope); [DllImport("user32")] static extern bool CreateCaret(IntPtr w, IntPtr b, int x, int y); [DllImport("user32")] static extern bool SetCaretPos(int x, int y); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
  object pane; public Bare() { Text = "bare"; StartPosition = FormStartPosition.Manual; Location = new Point(60, 60); Size = new Size(800, 640); BackColor = Color.White; Font = new Font("Segoe UI", 14); }
  protected override void OnPaint(PaintEventArgs e) { e.Graphics.DrawString(said, Font, Brushes.Black, 20, 20); e.Graphics.DrawString("the caret is here", Font, Brushes.Black, 40, 520); } string said = "";
  [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e); public static void Press() { mouse_event(2, 0, 0, 0, IntPtr.Zero); mouse_event(4, 0, 0, 0, IntPtr.Zero); } public static void Pump(int ms) { Rest(ms); }
  [DllImport("imm32")] static extern bool ImmAssociateContextEx(IntPtr w, IntPtr c, uint f); public void Method(bool on) { ImmAssociateContextEx(Handle, IntPtr.Zero, on ? 0x10u : 0u); }
  // Calls it, and says when it came and went during two seconds.
  public string Watch() { byte done; SetInputScope(Handle, 0); int e = ((IPane2)pane).TryShow(out done); var from = DateTime.Now; var s = "answer " + done + (e != 0 ? " error " + e.ToString("x") : ""); string last = ""; while ((DateTime.Now - from).TotalMilliseconds < 2200) { Application.DoEvents(); Thread.Sleep(10); var now = IsThere() ? "there" : "away"; if (now != last) { s += ", " + now + " at " + (int)(DateTime.Now - from).TotalMilliseconds; last = now; } } return s; }
  static void Rest(int ms) { var u = DateTime.Now.AddMilliseconds(ms); while (DateTime.Now < u) { Application.DoEvents(); Thread.Sleep(5); } }
  public string Say(string t) { said = t; Invalidate(); Activate(); SetForegroundWindow(Handle); Rest(200); return t; }
  public string Pane() { if (pane != null) return "there"; IntPtr n; WindowsCreateString("Windows.UI.ViewManagement.InputPane", 35, out n); var i = new Guid("75CF2C57-9195-4931-8332-F0B409E916AF"); object f; int e = RoGetActivationFactory(n, ref i, out f); if (e != 0) return "no factory " + e.ToString("x"); var j = new Guid("8A6B3F26-7090-4793-944C-C3F2CDE26276"); e = ((IInterop)f).ForWindow(Handle, ref j, out pane); return "pane " + e.ToString("x"); }
  public string Try(bool show, int scope) { if (scope >= 0) SetInputScope(Handle, scope); CreateCaret(Handle, IntPtr.Zero, 1, 24); SetCaretPos(40, 540); byte done; int e = show ? ((IPane2)pane).TryShow(out done) : ((IPane2)pane).TryHide(out done); Rest(1800); return (e != 0 ? "error " + e.ToString("x") : "answer " + done) + ", window at " + Left + "," + Top + " " + Width + "x" + Height; }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version); $([T]::Kind())"; Get-Service TabletInputService, TextInputManagementService -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name): $($_.Status), $($_.StartType)" }
$k = 'HKCU:\Software\Microsoft\TabletTip\1.7'; if (!(Test-Path $k)) { New-Item $k -Force | Out-Null }; foreach ($v in @('EnableDesktopModeAutoInvoke', 1), @('TipbandDesiredVisibility', 1), @('DisableNewKeyboardExperience', 0)) { Set-ItemProperty $k $v[0] $v[1] -Type DWord }
foreach ($s in 'TabletInputService', 'TextInputManagementService') { if (Get-Service $s -ErrorAction SilentlyContinue) { try { Set-Service $s -StartupType Manual -ErrorAction Stop; Start-Service $s -ErrorAction Stop; "$s runs" } catch { "$s`: $($_.Exception.Message)" } } }
Get-Process TabTip, TextInputHost, ctfmon -ErrorAction SilentlyContinue | ForEach-Object { "runs: $($_.Name)" }
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; foreach ($i in 1..40) { Start-Sleep -Milliseconds 500; try { if ((Invoke-WebRequest http://127.0.0.1:8765/tapped.html -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200) { break } } catch {} }; [T]::Hide()
# Once those questions are gone, Windows 11 opens the start menu.
Start-Sleep 2; if ([Hands]::Front() -match 'CoreWindow') { hands key escape wait 1000 }; "in front: $([Hands]::Front())"
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
function look($what, $name) { "  $what`: $([T]::Where())"; [Hands]::Shot("$PWD\out\$name.png") }
Remove-ItemProperty $k TouchKeyboardTapInvoke -ErrorAction SilentlyContinue
# ONLY=method: the input method is switched on for the window in the same moment, as when the caret comes into a field: how long before the call does that have to be, so that the keyboard stays?
$b = New-Object Bare; $b.Show(); "a bare window: $($b.Pane())"; $null = $b.Say('hello'); $null = [T]::Tap(300, 300); [Bare]::Pump(300); $null = $b.Try($true, 0); $null = $b.Try($false, -1); [Bare]::Pump(1500)
foreach ($round in 1, 2, 3) { foreach ($wait in -1, 0, 50, 100, 200, 300, 500) {
    $null = $b.Say("round $round, $wait ms"); $b.Method($false); [Bare]::Pump(700); $null = [T]::Tap(300, 300); [Bare]::Pump(60); if ($wait -ge 0) { $b.Method($true); if ($wait) { [Bare]::Pump($wait) } }
    "  $(if ($wait -lt 0) { 'without a method' } else { "$wait ms after the method" }): $($b.Watch())"; $null = $b.Try($false, -1); [Bare]::Pump(900) } }
$b.Close(); Stop-Process $server -Force; exit 0
