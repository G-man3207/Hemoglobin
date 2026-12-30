# Which process of ours grows, by what, and how often: the old build (old/) and the new one (next/) in turns, some 20 short rounds of each with the page of the window script: private MB of the page processes in the order they began
# (the interface, the page, the one in reserve), and for one of more than 60 MB what lies in its pieces of memory.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Linq; using System.Runtime.InteropServices; using System.Text;
public static class M {
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] struct Info { public IntPtr at, whole; public uint rights; public ushort part, zero; public IntPtr size; public uint state, now, kind, more; }
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr p, IntPtr at, out Info i, IntPtr n);
  [DllImport("kernel32")] static extern bool ReadProcessMemory(IntPtr p, IntPtr at, byte[] into, IntPtr n, out IntPtr got);
  static string Say(byte[] b, int n) { var s = new StringBuilder(); for (int i = 0; i < n; i++) s.Append(b[i] >= 32 && b[i] < 127 ? (char)b[i] : '.'); return s.ToString(); }
  class Piece { public long at, size, first, room; public uint kind, rights; public int parts; }
  /// All committed memory by its kind, and the largest reservations: MB, how many parts, and what stands at four places in it.
  public static string Pieces(int id, int most) { var p = OpenProcess(0x400 | 0x10, false, id); var all = new Dictionary<long, Piece>(); Info i; long at = 0;
    while (VirtualQueryEx(p, (IntPtr)at, out i, (IntPtr)Marshal.SizeOf(typeof(Info))) != IntPtr.Zero) { if (i.state != 0x10000) { long k = (long)i.whole; Piece x; if (!all.TryGetValue(k, out x)) { x = new Piece { at = k, kind = i.kind }; all[k] = x; } x.room += (long)i.size; if (i.state == 0x1000) { if (x.parts++ == 0) { x.first = (long)i.at; x.rights = i.now; } x.size += (long)i.size; } } at = (long)i.at + (long)i.size; if (at <= 0) break; }
    var s = new StringBuilder(); foreach (var g in all.Values.GroupBy(y => y.kind)) s.AppendFormat("        kind {0:X}: {1:0.0} MB in {2}\r\n", g.Key, g.Sum(y => y.size) / 1048576.0, g.Count());
    s.AppendLine("        private sizes: " + string.Join(" ", all.Values.Where(y => y.kind == 0x20000 && y.size > 200000).OrderByDescending(y => y.size).Select(y => (y.size / 1048576.0).ToString("0.0"))));
    foreach (var x in all.Values.Where(y => y.kind != 0x1000000).OrderByDescending(y => y.size).Take(most)) { s.AppendFormat("        {0,7:0.0} MB of {1:0.0} kind {2:X} rights {3:X} in {4} at {5:X}:", x.size / 1048576.0, x.room / 1048576.0, x.kind, x.rights, x.parts, x.at); foreach (var off in new long[] { 0, x.size / 4, x.size / 2, x.size * 3 / 4 }) { var b = new byte[40]; IntPtr got; bool ok = ReadProcessMemory(p, (IntPtr)(x.first + (off & ~4095L) + (off > 0 ? 512 : 0)), b, (IntPtr)40, out got); s.Append(" |" + (ok ? BitConverter.ToString(b, 0, 12).Replace("-", "") + " " + Say(b, 40) : "?")); } s.AppendLine(); }
    CloseHandle(p); return s.ToString(); }
  [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [M]::Hide()
foreach ($x in @('old', 'one'), @('next', 'two')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[1] hemo.exe } }
$told = @{ one = 0; two = 0 }; $large = @{ one = 0; two = 0 }; $rounds = @{ one = 0; two = 0 }
function look($x) { $o = @(); foreach ($q in (Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object { $_.CommandLine -match '--page' } | Sort-Object CreationDate)) { $mb = [int]($q.PrivatePageCount / 1MB); $o += $mb; if ($mb -gt 60) { $script:big = $true; if ($script:told[$x] -lt 5) { $script:told[$x]++; $script:more += "      number $($o.Count), $mb MB, working $([int]($q.WorkingSetSize / 1MB)), $($q.ThreadCount) threads:`r`n" + [M]::Pieces($q.ProcessId, 24) } } }; $o -join ' ' }
$was = $env:LOCALAPPDATA; foreach ($x in 'one', 'two') { mkdir "$env:TEMP\grows-$x" -Force | Out-Null }
$from = Get-Date
while (((Get-Date) - $from).TotalSeconds -lt 420) { foreach ($x in 'one', 'two') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }
  $env:LOCALAPPDATA = "$env:TEMP\grows-$x"; $more = @(); $big = $false; Start-Process ".\$x\hemo.exe" 'http://127.0.0.1:8765/index.html'; $env:LOCALAPPDATA = $was; Start-Sleep -Milliseconds 3500
  $a = look $x; hands move 500 500 by 1 1 key f9 wait 700 wheel 0 -120 wait 600 wheel 0 360 wait 600; $b = look $x; hands key ctrl+t wait 800 key ctrl+w wait 900; $c = look $x; Start-Sleep 1; $d = look $x
  $rounds[$x]++; if ($big) { $large[$x]++ }; "$x`: $a | $b | $c | $d$(if ($big) { '   <--' })"; $more
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep -Milliseconds 400 } }
"more than 60 MB: one $($large.one) of $($rounds.one), two $($large.two) of $($rounds.two)"
Stop-Process $server -Force; exit 0
