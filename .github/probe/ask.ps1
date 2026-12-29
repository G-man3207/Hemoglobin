# Two tabs clicked in turns, every 450 ms, as a hand does it: does each click choose its tab, and are both still there at the end, in one window? In a window and in one that fills the screen. For the build of next/ and that of old/. ONLY='next,old 200': these, so many rounds each. The first three misses are photographed and described.
$env:ONLY = 'next,old 200'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class T {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint how, int x, int y, uint data, UIntPtr more); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] public static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint how); [DllImport("user32")] static extern void keybd_event(byte key, byte scan, uint how, UIntPtr more);
  public static string Title(IntPtr w) { var t = new StringBuilder(400); GetWindowTextW(w, t, 400); return t.ToString(); }
  public static List<IntPtr> All() { var all = new List<IntPtr>(); EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == "Hemoglobin" && Title(w) != "") all.Add(w); return true; }, IntPtr.Zero); return all; }
  public static bool Front(IntPtr w) { for (int i = 0; i < 10 && GetForegroundWindow() != w; i++) { keybd_event(0x12, 0, 0, UIntPtr.Zero); keybd_event(0x12, 0, 2, UIntPtr.Zero); SetForegroundWindow(w); Thread.Sleep(200); } return GetForegroundWindow() == w; }
  static int x = 400, y = 300; static readonly Random R = new Random(7);
  /// Over there in some steps, down, a hand that isn't quite still, and up.
  public static void Click(int nx, int ny) {
    int fx = x, fy = y; for (int i = 1; i <= 8; i++) { SetCursorPos(fx + (nx - fx) * i / 8, fy + (ny - fy) * i / 8); mouse_event(1, 0, 0, 0, UIntPtr.Zero); Thread.Sleep(6); }
    x = nx; y = ny; mouse_event(2, 0, 0, 0, UIntPtr.Zero); Thread.Sleep(25); int k = R.Next(3); if (k > 0) { SetCursorPos(x + k, y + k - 1); mouse_event(1, 0, 0, 0, UIntPtr.Zero); } Thread.Sleep(25); mouse_event(4, 0, 0, 0, UIntPtr.Zero); }
}
"@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
$who, $rounds = if ($env:ONLY) { $env:ONLY -split ' ' } else { 'next,old', '200' }
function tabs($w) { $c = New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ControlTypeProperty), ([System.Windows.Automation.ControlType]::TabItem); $r = @(); foreach ($e in [System.Windows.Automation.AutomationElement]::FromHandle($w).FindAll('Descendants', $c)) { $b = $e.Current.BoundingRectangle; if ($b.Width -gt 5) { $r += , @([int]($b.X + $b.Width / 3), [int]($b.Y + $b.Height / 2), $e.Current.Name) } }; , $r }
foreach ($x in $who -split ',') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { continue }; mkdir "is-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "is-$x" hemo.exe; "$x is $(& ".\is-$x\hemo.exe" --version)"
  $env:LOCALAPPDATA = "$env:TEMP\turns-$x"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\is-$x\hemo.exe" 'data:text/html,<title>one</title>first page'; Start-Sleep 4; & ".\is-$x\hemo.exe" 'data:text/html,<title>two</title>second page'; Start-Sleep 2
  $w = [T]::All()[0]; foreach ($how in 'window', 'whole') { [void][T]::ShowWindow($w, $(if ($how -eq 'whole') { 3 } else { 9 })); if ($how -eq 'window') { [void][T]::SetWindowPos($w, [IntPtr]::Zero, 90, 60, 860, 620, 0x40) }; Start-Sleep 1; $front = [T]::Front($w); Start-Sleep 1; $all = tabs $w
    "  $how, in front: $front; tabs: $(($all | ForEach-Object { "$($_[2]) at $($_[0]),$($_[1])" }) -join '; ')"; if ($all.Count -lt 2) { [Hands]::Shot("$PWD\out\$x-$how-none.png"); continue }
    $missed = 0; $done = 0; $begun = Get-Date
    foreach ($i in 1..[int]$rounds) { foreach ($t in $all[0], $all[1]) { [T]::Click($t[0], $t[1]); Start-Sleep -Milliseconds 330; $is = [T]::Title($w); $many = [T]::All().Count; $done++
        if ($is -notmatch "^$($t[2])" -or $many -ne 1) { Start-Sleep -Milliseconds 700; $late = [T]::Title($w); $missed++; if ($missed -le 3) { [Hands]::Shot("$PWD\out\$x-$how-$i.png"); "    MISSED in round $i, tab $($t[2]): the title is '$is', later '$late'; windows $many, later $([T]::All().Count): $(([T]::All() | ForEach-Object { [T]::Title($_) }) -join ' | '); tabs $((tabs $w | ForEach-Object { $_[2] }) -join ', ')" } } }
      if ($missed -ge 3 -or ((Get-Date) - $begun).TotalSeconds -gt 230) { break } }
    "  $how`: $done clicks, $missed missed; at the end windows $([T]::All().Count), tabs $((tabs $w | ForEach-Object { $_[2] }) -join ', ')" }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
exit 0
