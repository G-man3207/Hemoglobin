# The window at all the scales that a large screen has.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Collections.Generic;
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static string All() { var s = new SortedSet<string>(); var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) s.Add(m.width.ToString("0000") + "x" + m.height); return string.Join(" ", s); }
  public static int Largest() { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; var best = m; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if ((long)m.width * m.height >= (long)best.width * best.height) best = m; return ChangeDisplaySettingsW(ref best, 0); }
}
"@
[Hands]::Sharp()
"modes: $([Glass]::All())"; "largest: $([Glass]::Largest())"; Start-Sleep 3
$n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex | Select-Object -First 1
Start-Process "$env:LOCALAPPDATA\Programs\Hemoglobin\Hemoglobin.exe" '"data:text/html,<body style=''font:16px system-ui;border:1px solid red''><h1>Sharp letters</h1><p>The quick brown fox jumps over the lazy dog 0123456789</p><button>A button</button><script>setInterval(()=>document.title=innerWidth+''x''+innerHeight+''@''+devicePixelRatio,200)</script>"'
Start-Sleep 4; hands by 1 1
$screen = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds; "screen: $screen"
foreach ($k in 0, 1, 2, 3, 4, 5, -1, -2, 0) { [Hands]::Scale($k); Start-Sleep 3; $r = [Hands]::Place(); "step ${k}: $([Hands]::Title()) at $($r.X),$($r.Y) $($r.Width)x$($r.Height)"; shot "step$k" }
$r = [Hands]::Place(); hands click ($r.Width - 23) 18 wait 2000; "left: $((Get-Process Hemoglobin -ErrorAction SilentlyContinue | Measure-Object).Count)"
exit 0
