# The mouse pointers that a website brings itself: which picture has Windows for each of six, and which of its pixels points, in ours and in Edge? At 100 % and at 150 %. Each is drawn on white and on black, and compared.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Text;
public static class P {
  [StructLayout(LayoutKind.Sequential)] struct Info { public int size, flags; public IntPtr cursor; public int x, y; } [StructLayout(LayoutKind.Sequential)] struct Icon { public int isIcon, x, y; public IntPtr mask, colour; } [StructLayout(LayoutKind.Sequential)] struct Map { public int type, width, height, row; public short planes, bits; public IntPtr at; }
  [DllImport("user32")] static extern bool GetCursorInfo(ref Info i); [DllImport("user32")] static extern bool GetIconInfo(IntPtr h, out Icon i); [DllImport("user32")] static extern bool DrawIconEx(IntPtr dc, int x, int y, IntPtr h, int w, int t, uint step, IntPtr brush, uint how); [DllImport("gdi32")] static extern int GetObjectW(IntPtr h, int n, out Map m); [DllImport("gdi32")] static extern bool DeleteObject(IntPtr h); [DllImport("user32")] static extern IntPtr CopyIcon(IntPtr h);
  /// Draws the pointer that shows now twice into this file, and says what it is.
  public static string Now(string file) { var i = new Info { size = Marshal.SizeOf(typeof(Info)) }; if (!GetCursorInfo(ref i) || i.cursor == IntPtr.Zero) return "none"; var h = CopyIcon(i.cursor); Icon c; if (!GetIconInfo(h, out c)) return "unknown"; Map m; GetObjectW(c.colour != IntPtr.Zero ? c.colour : c.mask, Marshal.SizeOf(typeof(Map)), out m);
    using (var b = new Bitmap(260, 130)) { using (var g = Graphics.FromImage(b)) { g.Clear(Color.White); g.FillRectangle(Brushes.Black, 130, 0, 130, 130); var dc = g.GetHdc(); DrawIconEx(dc, 1, 1, h, 0, 0, 0, IntPtr.Zero, 3); DrawIconEx(dc, 131, 1, h, 0, 0, 0, IntPtr.Zero, 3); g.ReleaseHdc(dc); } b.Save(file); }
    if (c.colour != IntPtr.Zero) DeleteObject(c.colour); DeleteObject(c.mask); return m.width + "x" + (c.colour != IntPtr.Zero ? m.height : m.height / 2) + ", points at " + c.x + "," + c.y; }
  public static string Differ(string a, string b) { using (var x = new Bitmap(a)) using (var y = new Bitmap(b)) { int n = 0, most = 0; for (int j = 0; j < x.Height; j++) for (int i = 0; i < x.Width; i++) { var p = x.GetPixel(i, j); var q = y.GetPixel(i, j); int d = Math.Max(Math.Abs(p.R - q.R), Math.Max(Math.Abs(p.G - q.G), Math.Abs(p.B - q.B))); if (d > 0) n++; most = Math.Max(most, d); } return n + " pixels differ, by " + most + " at the most"; } }
}
"@
[Hands]::Sharp(); $server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($percent in 100, 150) { [Hands]::Scale($(if ($percent -eq 100) { 0 } else { 2 })); Start-Sleep 3; "=== $percent %"
  foreach ($who in 'ours', 'edge') { $url = 'http://127.0.0.1:8765/pointer.html'
    if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\pointer$percent --no-first-run --no-default-browser-check --window-position=0,0 --window-size=1000,700 $url" } else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\pointer$percent$who"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was }
    Start-Sleep 7; [Hands]::Shot("$PWD\out\$who-$percent.png")
    # Where the page begins: the first gray pixel of the first box.
    $b = New-Object System.Drawing.Bitmap "$PWD\out\$who-$percent.png"; $x0 = $null; for ($y = 60; $y -lt 420 -and $null -eq $x0; $y += 1) { for ($x = 0; $x -lt 500; $x += 1) { $c = $b.GetPixel($x, $y); if ($c.R -eq 238 -and $c.G -eq 238 -and $c.B -eq 238 -and $b.GetPixel($x + 40, $y + 40).R -eq 238 -and $b.GetPixel($x + 40, $y - 2).R -eq 255) { $x0 = $x; $y0 = $y; break } } }
    # A small screen may not go up to 150 %: how large the first box is says what it is.
    $wide = 0; if ($null -ne $x0) { while ($b.GetPixel($x0 + $wide, $y0 + 40).R -eq 238) { $wide++ } }; $b.Dispose()
    if ($null -eq $x0) { "  ${who}: no page"; continue }; $k = $wide / 100; "  ${who}: at $wide %"
    foreach ($i in 0..5) { $n = 'abcdef'[$i]; [System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point ([int]($x0 + (120 * $i + 50) * $k)), ([int]($y0 + 50 * $k)); [Hands]::Do(@('by', 1, 1)); Start-Sleep -Milliseconds 700; "  $who, $n`: $([P]::Now("$PWD\out\$n-$percent-$who.png"))" }
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
  foreach ($n in 'a', 'b', 'c', 'd', 'e', 'f') { if ((Test-Path "out\$n-$percent-ours.png") -and (Test-Path "out\$n-$percent-edge.png")) { "  $n`: $([P]::Differ("$PWD\out\$n-$percent-ours.png", "$PWD\out\$n-$percent-edge.png"))" } } }
Stop-Process $server -Force; exit 0
