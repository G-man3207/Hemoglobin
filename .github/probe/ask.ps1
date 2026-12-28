# Which process of ours grows by what, step by step, in the old build (old/) and the new one (next/): private MB of each page process in the order they began, and its largest pieces of private memory.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Linq; using System.Runtime.InteropServices; using System.Text;
public static class M {
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] struct Info { public IntPtr at, whole; public uint rights; public ushort part, zero; public IntPtr size; public uint state, now, kind, more; }
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr p, IntPtr at, out Info i, IntPtr n);
  /// How much private memory is committed in reservations of which size: MB, the largest first.
  public static string Private(int id) { var p = OpenProcess(0x400 | 0x10, false, id); var all = new Dictionary<long, long>(); Info i; long at = 0; while (VirtualQueryEx(p, (IntPtr)at, out i, (IntPtr)Marshal.SizeOf(typeof(Info))) != IntPtr.Zero) { if (i.kind == 0x20000 && i.state == 0x1000) { long k = (long)i.whole; all[k] = (all.ContainsKey(k) ? all[k] : 0) + (long)i.size; } at = (long)i.at + (long)i.size; if (at <= 0) break; } CloseHandle(p); return string.Join(" ", all.Values.OrderByDescending(x => x).Take(9).Select(x => (x / 1048576.0).ToString("0.0"))) + " of " + all.Count; }
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in @('old', 'one'), @('next', 'two')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[1] hemo.exe } }
function look($when) { "  $when"; Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object { $_.CommandLine -match '--page' } | Sort-Object CreationDate | ForEach-Object { "      {0:HH:mm:ss.fff} private {1:0} MB, {2} threads: {3}" -f $_.CreationDate, ($_.PrivatePageCount / 1MB), $_.ThreadCount, [M]::Private($_.ProcessId) } }
foreach ($x in 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; "--- $x"
  $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\grows-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" 'http://127.0.0.1:8765/page.html'; $env:LOCALAPPDATA = $was; Start-Sleep 6; [M]::Hide(); [Hands]::Restore(); Start-Sleep 1; look 'at rest'
  hands click 200 200 wait 500 type hello wait 1000; look 'a field with a word'
  hands key win+. wait 2500; look 'the window for emoji is open'; hands type smile wait 1500 key enter wait 500 key escape wait 1000; look 'and closed'
  hands move 400 500 wait 300 wheel 0 -120 wait 700; look 'a notch of the wheel'; foreach ($i in 1..6) { hands wheel 0 -120 wait 100 }; hands wait 1500; look 'six more'; Start-Sleep 13; look 'and 13 s later'
  hands key ctrl+t wait 1500; look 'a new tab'; hands key ctrl+w wait 1000; look 'and gone'; [Hands]::Shot("$PWD\out\$x.png"); Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
Stop-Process $server -Force; exit 0
