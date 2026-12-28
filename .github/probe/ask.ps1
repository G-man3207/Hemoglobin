# Everyday websites on Windows, one after the other in tabs, ours (next/) and then Edge, each over the whole screen of 1920x1080: a picture of the top and one after the wheel turned.
# $env:PART of $env:PARTS says which lines of sites.txt.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m);
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m);
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
  public static string Title(IntPtr w) { var n = new StringBuilder(400); GetWindowTextW(w, n, 400); return n.ToString(); }
  public static void Front(IntPtr w) { keybd_event(0x12, 0, 0, IntPtr.Zero); ShowWindow(w, 3); SetForegroundWindow(w); keybd_event(0x12, 0, 2, IntPtr.Zero); System.Threading.Thread.Sleep(300); }
  /// Turns the wheel over the middle of the screen.
  public static void Down(int times) { SetCursorPos(960, 640); for (int i = 0; i < times; i++) { mouse_event(0x800, 0, 0, -120, IntPtr.Zero); System.Threading.Thread.Sleep(60); } }
  public static void Away() { SetCursorPos(1916, 700); mouse_event(1, 0, 1, 0, IntPtr.Zero); }
}
"@
[Hands]::Sharp(); "the screen: $([W]::Set(1920, 1080))"; Start-Sleep 3
$jpeg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object MimeType -eq 'image/jpeg'; $how = New-Object System.Drawing.Imaging.EncoderParameters 1; $how.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), 82L
function picture($name) { $b = New-Object System.Drawing.Bitmap 1920, 1080; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(0, 0, 0, 0, $b.Size); $b.Save("$PWD\out\$name.jpg", $jpeg, $how); $g.Dispose(); $b.Dispose() }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
"ours $(.\hemo.exe --version), Edge $((Get-Item $edge).VersionInfo.ProductVersion), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS, $((Get-CimInstance Win32_OperatingSystem).Caption)"
$all = @(Get-Content .github\probe\sites.txt | Where-Object { $_ -and $_ -notmatch '^#' }); $mine = for ($i = [int]$env:PART - 1; $i -lt $all.Count; $i += [int]$env:PARTS) { $all[$i] }
$has = "--user-data-dir=$env:TEMP\sites-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', '--hide-crash-restore-bubble'
foreach ($who in 'ours', 'edge') {
  "=== $who"
  if ($who -eq 'ours') { Start-Process .\hemo.exe 'about:blank'; $kind = 'Hemoglobin' } else { Start-Process $edge ($has + 'about:blank'); $kind = 'Chrome_WidgetWin_1' }
  Start-Sleep 7
  foreach ($line in $mine) {
    $name, $url = $line -split ' ', 2
    if ($who -eq 'ours') { Start-Process .\hemo.exe $url } else { Start-Process $edge ($has + $url) }
    Start-Sleep 3; $w = [W]::Find($kind); [W]::Front($w); [W]::Away(); Start-Sleep 9; picture "$name-1-$who"; $t = [W]::Title($w)
    [W]::Down(12); [W]::Away(); Start-Sleep 4; picture "$name-2-$who"
    "$name`: $t"
    try { [Hands]::Do(@('key', 'ctrl+w', 'wait', '900')) } catch { "  $_" }
  }
  $p = Get-Process $(if ($who -eq 'ours') { 'hemo' } else { 'msedge' }) -ErrorAction SilentlyContinue; "$who at the end: $(@($p).Count) processes, $([int](($p | Measure-Object PrivateMemorySize64 -Sum).Sum / 1MB)) MB"; $p | Stop-Process -Force; Start-Sleep 2
}
exit 0
