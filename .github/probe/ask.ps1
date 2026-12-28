# What the memory with the picture of a page takes, in the old build (old/) and the new one (next/): what is committed of shared memory (VirtualQueryEx: sections count for the whole system and are in no process's private bytes), and the working set, when a page is there, while it scrolls, 14 s after that, and with ten more tabs that nobody scrolled. ONLY='1280x800,1920x1080': the sizes of the window.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class M {
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] struct Info { public IntPtr at, whole; public uint rights; public ushort part, zero; public IntPtr size; public uint state, now, kind, more; }
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr p, IntPtr at, out Info i, IntPtr n);
  /// MB of memory that is shared, can be written to, and is committed; and how much is only reserved.
  public static double[] Shared(int id) { var p = OpenProcess(0x400 | 0x10, false, id); double yes = 0, no = 0; Info i; long at = 0; while (VirtualQueryEx(p, (IntPtr)at, out i, (IntPtr)Marshal.SizeOf(typeof(Info))) != IntPtr.Zero) { if (i.kind == 0x40000) { if (i.state == 0x1000 && i.now == 4) yes += (long)i.size; if (i.state == 0x2000) no += (long)i.size; } at = (long)i.at + (long)i.size; if (at <= 0) break; } CloseHandle(p); return new[] { yes / 1048576, no / 1048576 }; }
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w);
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { found = w; return false; } return true; }, IntPtr.Zero); return found; }
}
"@
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; "the screen: $([Glass]::Set(1920, 1080))"
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in @('old', 'one'), @('next', 'two')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[1] hemo.exe } }
function counted($when) { $all = Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Sort-Object ProcessId; $page = $all | Where-Object { $_.CommandLine -match '--page' } | Sort-Object WorkingSetSize -Descending | Select-Object -First 1
  $s = [M]::Shared($page.ProcessId); $b = $all | Where-Object { $_.CommandLine -notmatch '--(page|user32)' } | Select-Object -First 1; $t = [M]::Shared($b.ProcessId); $c = (Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory).CommittedBytes / 1MB
  "    {0}: the page's shared memory {1:0.0} MB committed ({2:0} reserved), its working set {3:0} MB, private {4:0} MB; the browser's {5:0.0} MB committed, working set {6:0} MB; the system {7:0} MB committed" -f $when, $s[0], $s[1], ($page.WorkingSetSize / 1MB), ($page.PrivatePageCount / 1MB), $t[0], ($b.WorkingSetSize / 1MB), $c }
foreach ($size in $(if ($env:ONLY) { $env:ONLY -split ',' } else { '1280x800', '1920x1080' })) { $wide, $high = $size -split 'x' | ForEach-Object { [int]$_ }
  foreach ($x in 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; "--- $size, $x`: $(& ".\$x\hemo.exe" --version)"
    $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\room-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" 'http://127.0.0.1:8765/seams.html?static&still'; $env:LOCALAPPDATA = $was; Start-Sleep 5
    $w = [M]::Find('Hemoglobin'); $null = [M]::MoveWindow($w, 0, 0, $wide, $high, $true); $null = [M]::SetForegroundWindow($w); Start-Sleep 3; counted 'at rest, never scrolled'
    hands move 500 400 wait 200; foreach ($i in 1..40) { hands wheel 0 -120 wait 60 }; counted 'while it scrolls'; Start-Sleep 14; counted '14 s after that'
    foreach ($i in 1..40) { hands wheel 0 -120 wait 60 }; Start-Sleep 14; counted 'once more, and 14 s'; $null = [M]::MoveWindow($w, 0, 0, $wide - 200, $high - 150, $true); Start-Sleep 2; $null = [M]::MoveWindow($w, 0, 0, $wide, $high, $true); Start-Sleep 2; foreach ($i in 1..20) { hands wheel 0 120 wait 60 }; counted 'smaller, larger, and scrolled up'
    foreach ($i in 1..10) { hands key ctrl+t wait 300 type "http://127.0.0.1:8765/seams.html?static&still&$i" key enter wait 900 }; Start-Sleep 3
    $sum = 0; $working = 0; foreach ($p in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object { $_.CommandLine -match '--page' }) { $sum += [M]::Shared($p.ProcessId)[0]; $working += $p.WorkingSetSize / 1MB }; "    with ten more tabs: {0:0} MB committed of all pictures, {1:0} MB of working sets, the system {2:0} MB" -f $sum, $working, ((Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory).CommittedBytes / 1MB)
    [Hands]::Shot("$PWD\out\$size-$x.png"); Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
Stop-Process $server -Force; exit 0
