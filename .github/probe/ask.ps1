# The very first start with a page in Chinese, Japanese, Korean and with emoji: does it show boxes until the browser knows which fonts there are? old/ (0.7.1) and next/ in turns, each time with a new profile: every picture that differs from the last one, with its time.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; Add-Type -ReferencedAssemblies System.Drawing, System.Core @"
using System; using System.Collections.Generic; using System.Diagnostics; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Threading;
public static class Film { public static string Take(int ms, string to) { var c = Stopwatch.StartNew(); var b = new Bitmap(1000, 700, PixelFormat.Format32bppRgb); var g = Graphics.FromImage(b); int[] all = new int[700000]; long last = 0; var kept = new List<Bitmap>(); var when = new List<long>();
    while (c.ElapsedMilliseconds < ms) { long t = c.ElapsedMilliseconds; g.CopyFromScreen(0, 0, 0, 0, b.Size); var d = b.LockBits(new Rectangle(0, 0, 1000, 700), ImageLockMode.ReadOnly, b.PixelFormat); Marshal.Copy(d.Scan0, all, 0, all.Length); b.UnlockBits(d); long h = 17; for (int i = 0; i < all.Length; i += 2) h = h * 31 + all[i]; if (h != last && kept.Count < 60) { last = h; kept.Add((Bitmap)b.Clone()); when.Add(t); } Thread.Sleep(5); }
    var s = ""; for (int i = 0; i < kept.Count; i++) { kept[i].Save(to + "-" + when[i].ToString("0000") + ".png"); s += when[i] + " "; } return kept.Count + " pictures: " + s; } }
"@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "${x}: $(& "p-$x\hemo.exe" --version)" }
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Z { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } } }
"@
[Z]::Hide(); Start-Sleep 1
$page = "file:///$("$PWD\.github\probe\boxes.html" -replace '\\', '/')"; $was = $env:LOCALAPPDATA; $order = if ($env:ONLY -eq 'old') { 'old', 'next', 'old', 'next' } else { 'next', 'old', 'next', 'old' }; $n = 0
foreach ($x in $order) { $n++; $data = "$PWD\d-$n"; mkdir $data -Force | Out-Null; $env:LOCALAPPDATA = $data; $p = Start-Process "p-$x\hemo.exe" $page -PassThru; $env:LOCALAPPDATA = $was; "$n ${x}: $([Film]::Take(7000, "$PWD\out\$n-$x"))"; Get-Process hemo, Hemoglobin -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
exit 0
