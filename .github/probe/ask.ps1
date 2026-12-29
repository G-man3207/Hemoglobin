# Does the window come to the front when somebody starts the browser? Typed in a terminal, by `start` there, by Enter in a folder, by Win+R, and by a script in the background while a terminal is in front: ours of old/ and next/, and Edge.
mkdir out, old1, next1 -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class Front {
  [DllImport("user32")] static extern IntPtr GetForegroundWindow(); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int a, int b, uint how); [DllImport("user32")] static extern bool SetCursorPos(int x, int y);
  [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr m); [DllImport("user32")] static extern bool PostMessageW(IntPtr w, uint m, IntPtr a, IntPtr b); [DllImport("user32")] static extern bool GetWindowRect(IntPtr w, int[] r);
  [StructLayout(LayoutKind.Sequential)] struct Input { public int kind, gap; public short vk, scan; public int flags, time, gap2; public IntPtr more; public long pad; } [DllImport("user32")] static extern uint SendInput(uint n, Input[] i, int size);
  public static string Name(IntPtr w) { var k = new StringBuilder(200); GetClassNameW(w, k, 200); var t = new StringBuilder(400); GetWindowTextW(w, t, 400); return k + " '" + t + "'"; }
  public static string Now() { var w = GetForegroundWindow(); return w == IntPtr.Zero ? "nothing" : Name(w); }
  public static List<string> All() { var o = new List<string>(); EnumWindows((w, m) => { if (IsWindowVisible(w)) o.Add(Name(w)); return true; }, IntPtr.Zero); return o; }
  public static IntPtr Find(string part) { IntPtr f = IntPtr.Zero; EnumWindows((w, m) => { if (f == IntPtr.Zero && IsWindowVisible(w) && Name(w).Contains(part)) f = w; return true; }, IntPtr.Zero); return f; }
  /// A click on its bar, after it was put above all others, as somebody would.
  public static string Click(IntPtr w) { SetWindowPos(w, (IntPtr)(-1), 150, 120, 760, 420, 0x10); Thread.Sleep(300); SetCursorPos(150 + 420, 120 + 300); mouse_event(2, 0, 0, 0, IntPtr.Zero); Thread.Sleep(60); mouse_event(4, 0, 0, 0, IntPtr.Zero); Thread.Sleep(400); SetWindowPos(w, (IntPtr)(-2), 0, 0, 0, 0, 0x13); Thread.Sleep(300); return Now(); }
  public static void Type(string s) { foreach (var c in s) foreach (var up in new[] { 0, 2 }) { var i = new Input { kind = 1, vk = 0, scan = (short)c, flags = 4 | up }; SendInput(1, new[] { i }, Marshal.SizeOf(typeof(Input))); Thread.Sleep(4); } }
  public static void Key(byte k, byte with) { if (with != 0) keybd_event(with, 0, 0, IntPtr.Zero); keybd_event(k, 0, 0, IntPtr.Zero); Thread.Sleep(40); keybd_event(k, 0, 2, IntPtr.Zero); if (with != 0) keybd_event(with, 0, 2, IntPtr.Zero); Thread.Sleep(150); }
  public static void Close(IntPtr w) { PostMessageW(w, 0x10, IntPtr.Zero, IntPtr.Zero); }
}
'@
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; "at first in front: $([Front]::Now())"
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "${x}1" hemo.exe; $p = [IO.File]::ReadAllBytes("$PWD\${x}1\hemo.exe"); $p[[BitConverter]::ToInt32($p, 60) + 92] = 2; [IO.File]::WriteAllBytes("$PWD\${x}1\Hemoglobin.exe", $p) } }
$who = [ordered]@{ old = "$PWD\old1\hemo.exe"; next = "$PWD\next1\hemo.exe"; oldmenu = "$PWD\old1\Hemoglobin.exe"; nextmenu = "$PWD\next1\Hemoglobin.exe"; asked = "$PWD\next1\hemo.exe"; edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" }; $kinds = @{ old = 'Hemoglobin '''; next = 'Hemoglobin '''; oldmenu = 'Hemoglobin '''; nextmenu = 'Hemoglobin '''; asked = 'Hemoglobin '''; edge = 'Chrome_WidgetWin_1 ''' }
$page = "data:text/html,<title>here</title>"
function gone { Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Get-Process cmd -ErrorAction SilentlyContinue | Where-Object { $_.Id -in $script:mine } | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 1; foreach ($t in 'CabinetWClass', 'ownterm') { $w = [Front]::Find($t); if ($w -ne [IntPtr]::Zero) { [Front]::Close($w) } }; Start-Sleep 1 }
function terminal { $p = Start-Process cmd.exe "/k title ownterm" -PassThru; $script:mine += $p.Id; foreach ($i in 1..40) { Start-Sleep -Milliseconds 250; $w = [Front]::Find('ownterm'); if ($w -ne [IntPtr]::Zero) { break } }; Start-Sleep 1; [Front]::Click($w) }
$script:mine = @()
Start-Process explorer.exe "/select,`"$PWD\old1\hemo.exe`""; Start-Sleep 8
foreach ($way in 'typed', 'start', 'folder', 'run', 'script', 'folder') { "=== $way"
  foreach ($x in $who.Keys) { if ($x -eq 'asked' -and $way -ne 'script') { continue }; $env:HEMO_AGAIN = if ($x -eq 'asked') { '1' } else { $null }; $exe = $who[$x]; $url = if ($x -eq 'edge') { '--no-first-run about:blank' } else { '' }; gone; $before = ''
    switch ($way) {
      'typed' { $before = terminal; [Front]::Type("`"$exe`" $url"); [Front]::Key(13, 0) }
      'start' { $before = terminal; [Front]::Type("start `"`" `"$exe`" $url"); [Front]::Key(13, 0) }
      'folder' { Start-Process explorer.exe "/select,`"$exe`""; Start-Sleep 4; $before = [Front]::Now(); [Front]::Key(13, 0) }
      'run' { [Front]::Key(0x52, 0x5B); Start-Sleep 2; $before = [Front]::Now(); [Front]::Type("`"$exe`" $url"); Start-Sleep -Milliseconds 300; [Front]::Key(13, 0) }
      'script' { $before = terminal; Start-Process $exe $(if ($url) { $url } else { 'about:blank' }) } }
    $came = 0; $first = ''; foreach ($i in 1..60) { Start-Sleep -Milliseconds 100; if (-not $came -and [Front]::Find($kinds[$x]) -ne [IntPtr]::Zero) { $came = $i * 100 }; $now = [Front]::Now(); if (-not $first -and $now.StartsWith($kinds[$x].Trim("'").Trim())) { $first = $i * 100 } }
    "  $x`: $(if ($first) { "IN FRONT after some $first ms" } elseif ($came) { 'BEHIND' } else { 'no window' }), at the end in front: $([Front]::Now()) (before: $before)"; [Hands]::Shot("$PWD\out\$way-$x.png") } }
gone; exit 0
