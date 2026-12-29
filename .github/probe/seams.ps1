# (The animations of Windows are on, as at home; on a server they are off, and then pages scroll at once, not gliding. ONLY=still leaves them off.)
# Whether a list that scrolls and grows shows torn pictures: the old build (old/), the new one (next/) and Edge. The window is photographed as fast as that goes, only the ruler at its left, and each picture has to fit together.
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Threading;
public static class Seams {
  [DllImport("user32")] static extern IntPtr GetDC(IntPtr w); [DllImport("gdi32")] static extern IntPtr CreateCompatibleDC(IntPtr d); [DllImport("gdi32")] static extern IntPtr SelectObject(IntPtr d, IntPtr o);
  [DllImport("gdi32")] static extern IntPtr CreateDIBSection(IntPtr d, int[] info, uint use, out IntPtr bits, IntPtr s, uint at); [DllImport("gdi32")] static extern bool BitBlt(IntPtr d, int x, int y, int w, int h, IntPtr s, int sx, int sy, uint how); [DllImport("gdi32")] static extern bool GdiFlush();
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("dwmapi")] static extern int DwmFlush();
  [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, uint a, IntPtr b, uint how); public static bool Animate() { return SystemParametersInfoW(0x1043, 0, (IntPtr)1, 3); }
  /// `Left`: where the screen begins that is looked at.
  public static int X, Y, H, Left; static IntPtr screen, dc, bits; static int[] now;
  const int HIGH = 1400;
  static void Take(int x, int y, int w, int h) { if (dc == IntPtr.Zero) { timeBeginPeriod(1); screen = GetDC(IntPtr.Zero); dc = CreateCompatibleDC(screen); SelectObject(dc, CreateDIBSection(dc, new[] { 40, 1024, -HIGH, 1 | 32 << 16, 0, 0, 0, 0, 0, 0 }, 0, out bits, IntPtr.Zero, 0)); now = new int[1024 * HIGH]; } BitBlt(dc, 0, 0, w, h, screen, x, y, 0xCC0020); GdiFlush(); Marshal.Copy(bits, now, 0, 1024 * h); }
  static int B(int p) { return p & 255; } static int G(int p) { return p >> 8 & 255; } static int R(int p) { return p >> 16 & 255; }
  static bool Ruler(int p) { return B(p) == 77 && G(p) >= 128 && G(p) < 132; }
  /// Where the ruler is on the screen.
  public static string Find() { Take(Left, 0, 1024, HIGH); X = -1; int best = 100; for (int x = 0; x < 1000; x += 4) { int n = 0, top = -1, last = 0; for (int y = 0; y < HIGH; y++) if (Ruler(now[y * 1024 + x])) { n++; last = y; if (top < 0) top = y; } if (n > best) { best = n; X = x; Y = top; H = last - top + 1; break; } } if (X >= 0) X += Left + 4; return X < 0 ? "no ruler" : X + "," + Y + " " + H + " high"; }
  static List<int[]> all; static List<double> when;
  static void Watch(object ms) { var w = System.Diagnostics.Stopwatch.StartNew(); int[] was = null; Shots = 0; while (w.ElapsedMilliseconds < (int)ms) { Take(X, Y, 72, H); Shots++; var p = new int[H * 3]; for (int y = 0; y < H; y++) { p[y * 3] = now[y * 1024 + 8]; p[y * 3 + 1] = now[y * 1024 + 32]; p[y * 3 + 2] = now[y * 1024 + 56]; } bool same = was != null; for (int i = 0; same && i < p.Length; i++) same = p[i] == was[i]; if (!same) { all.Add(p); when.Add(w.Elapsed.TotalMilliseconds); was = p; } } }
  public static int Shots; public static string Eye;
  // By eye.exe of probe-glass, which takes what the compositor made, instead of photographs.
  static void Eyes(int ms, Action does) {
    var file = System.IO.Path.GetTempFileName(); var p = System.Diagnostics.Process.Start(new System.Diagnostics.ProcessStartInfo(Eye, X + " " + Y + " " + H + " " + ms + " " + file) { UseShellExecute = false, RedirectStandardOutput = true }); try { p.PriorityClass = System.Diagnostics.ProcessPriorityClass.High; } catch { } var said = p.StandardOutput.ReadLine(); if (said != "ready") throw new Exception(said); does(); int.TryParse(p.StandardOutput.ReadToEnd().Trim(), out Shots); p.WaitForExit();
    var b = System.IO.File.ReadAllBytes(file); System.IO.File.Delete(file); int one = 8 + H * 12; for (int at = 0; at + one <= b.Length; at += one) { when.Add(BitConverter.ToDouble(b, at)); var q = new int[H * 3]; Buffer.BlockCopy(b, at + 8, q, 0, H * 12); all.Add(q); }
  }
  /// Looks for so many milliseconds while `does` goes on, and says what it saw.
  public static string Look(int ms, Action does) {
    all = new List<int[]>(); when = new List<double>(); if (Eye != null) Eyes(ms, does); else { var t = new Thread(Watch) { Priority = ThreadPriority.Highest }; t.Start(ms); does(); t.Join(); }
    int torn = 0, holes = 0, back = 0, far = 0, moved = 0; string first = ""; double before = -1; double longest = 0;
    for (int k = 0; k < all.Count; k++) {
      var p = all[k]; bool bad = false, hole = false; string why = ""; double pos = -1;
      for (int y = 0; y < H; y++) {
        if (!Ruler(p[y * 3])) { hole = true; continue; }
        int line = R(p[y * 3]) | G(p[y * 3]) - 128 << 8, row = R(p[y * 3 + 1]) | G(p[y * 3 + 1]) - 64 << 8, high = R(p[y * 3 + 2]) | G(p[y * 3 + 2]) << 8;
        if (pos < 0 && y < 40) pos = row + line / (double)high;
        if (y + 1 == H || !Ruler(p[y * 3 + 3])) continue;
        int line2 = R(p[y * 3 + 3]) | G(p[y * 3 + 3]) - 128 << 8, row2 = R(p[y * 3 + 4]) | G(p[y * 3 + 4]) - 64 << 8;
        if (row2 == row ? line2 != line + 1 : row2 != row + 1 || line2 != 0 || line != high - 1) { if (!bad) why = "at " + y + " of " + H + ": row " + row + " line " + line + " of " + high + ", then row " + row2 + " line " + line2; bad = true; }
      }
      if (bad) { torn++; if (first == "") first = why; } if (hole) holes++;
      if (before >= 0 && pos >= 0) { if (pos < before - 0.004) { back++; far = Math.Max(far, (int)((before - pos) * 400)); } if (pos != before) moved++; }
      if (k > 0) longest = Math.Max(longest, when[k] - when[k - 1]); if (pos >= 0) before = pos;
    }
    return string.Format("{0} different pictures of {1} looks, {2} torn, {3} with a hole, {4} steps back (the largest about {5} px), the longest stand {6:0} ms, from row {7:0.0} to {8:0.0}{9}", all.Count, Shots, torn, holes, back, far, longest, Row(0), Row(all.Count - 1), (first == "" ? "" : "; " + first) + (Hz > 0 ? Steps() : ""));
  }
  /// How many pictures a second the screen has, once that is known: then `Look` also says how even the steps are, beat by beat.
  public static double Hz;
  static long Key(int[] p, int y) { return Ruler(p[y * 3]) ? ((long)(R(p[y * 3 + 1]) | G(p[y * 3 + 1]) - 64 << 8) << 16) + (R(p[y * 3]) | G(p[y * 3]) - 128 << 8) : -1; }
  static string Steps() {
    var steps = new List<double>(); int unclear = 0; double said = 0;
    for (int k = 1; k < all.Count; k++) {
      var where = new Dictionary<long, int>(); for (int y = 0; y < H; y++) { long key = Key(all[k - 1], y); if (key >= 0) where[key] = y; } int step = int.MinValue, old; for (int y = 0; y < H && step == int.MinValue; y += 7) { long key = Key(all[k], y); if (key >= 0 && where.TryGetValue(key, out old)) step = old - y; }
      if (step == 0) continue; double beats = (when[k] - said) * Hz / 1000; if (steps.Count > 0) for (int i = 1; i < (int)Math.Round(beats) && i < 100; i++) steps.Add(0); said = when[k]; if (step == int.MinValue) { unclear++; steps.Add(double.NaN); } else steps.Add(step);
    }
    int none = 0, run = 0, longest = 0; var differ = new List<double>(); for (int i = 0; i < steps.Count; i++) { if (steps[i] == 0) { none++; longest = Math.Max(longest, ++run); } else run = 0; if (i > 0 && steps[i] * steps[i - 1] > 0) differ.Add(200 * Math.Abs(steps[i] - steps[i - 1]) / Math.Abs(steps[i] + steps[i - 1])); }
    differ.Sort(); var first = new System.Text.StringBuilder(); for (int i = steps.Count / 3; i < steps.Count && i < steps.Count / 3 + 24; i++) first.Append(' ').Append(steps[i]);
    return string.Format("; STEPS: {0} of {1} beats without one (at most {2} in a row), {3} unclear, two neighbours differ by {4:0} % (a tenth by {5:0}), as{6}", none, steps.Count, longest, unclear, differ.Count == 0 ? 0 : differ[differ.Count / 2], differ.Count == 0 ? 0 : differ[differ.Count * 9 / 10], first);
  }
  static double Row(int k) { if (all.Count == 0) return 0; var p = all[k]; for (int y = 0; y < H; y++) if (Ruler(p[y * 3])) return (R(p[y * 3 + 1]) | G(p[y * 3 + 1]) - 64 << 8) + (R(p[y * 3]) | G(p[y * 3]) - 128 << 8) / 400.0; return -1; }
  public static void Wheel(int times, int each, int pause) { SetCursorPos(X + 300, Y + H / 2); for (int i = 0; i < times; i++) { mouse_event(0x800, 0, 0, each, IntPtr.Zero); Thread.Sleep(pause); } }
  public static string ByWheel(int times, int each, int pause) { return Look(times * pause + 1500, () => Wheel(times, each, pause)); }
}
'@
[Hands]::Sharp(); if ($env:ONLY -ne 'still') { "animations on: $([Seams]::Animate())" }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$url = 'http://127.0.0.1:8765/seams.html'
foreach ($x in @('one', 'old'), @('two', 'next')) { $zip = Get-ChildItem $x[1] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[0] hemo.exe; "$($x[0]) ($($x[1])/): $(& ".\$($x[0])\hemo.exe" --version)" } }
"$((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS"
# With `costs` of roll.ps1 also how many milliseconds of the processor each new picture took each process.
function turned($who, $name, $times, $each, $pause) {
  $counts = Get-Command costs -ErrorAction SilentlyContinue; if ($counts) { $a = costs }; $said = [Seams]::ByWheel($times, $each, $pause)
  if ($counts) { $b = costs; $n = [Math]::Max(1, [int]($said -split ' ')[0]); $said += "; MS A PICTURE: $(($b.Keys | Sort-Object { $a[$_] - $b[$_] } | ForEach-Object { "$_ $([Math]::Round(($b[$_] - $a[$_]) / $n, 2))" }) -join ', ')" }
  "$who, $name`: $said"; Start-Sleep 1
}
function rounds($who, $has_fingers) {
  Start-Sleep 1; "$who`: the ruler $([Seams]::Find()), $([Hands]::Title())"; [Hands]::Shot("$PWD\out\$($who -replace '\W', '-')$($size -replace '\W', '-').png"); if ([Seams]::X -lt 0) { return }
  # ONLY='static&still&gaps=150,180,200 SCREENS' of glass: only notches so many ms apart.
  if ("$url $env:ONLY" -match 'gaps=([0-9,]+)') { foreach ($g in $Matches[1] -split ',') { turned $who "a notch every $g ms" 16 -120 ([int]$g) }; return }
  turned $who 'wheel slowly' 25 -120 100; turned $who 'wheel fast' 80 -120 20; turned $who 'a touchpad' 150 -40 12; turned $who 'back up' 60 120 25
  if ($has_fingers) { "$who, a finger: $([Seams]::Look(6000, [Action]{ foreach ($i in 1..6) { [Hands]::Do(@('fingers', 1, 300, 440, 300, 110)); Start-Sleep -Milliseconds 440 } }))" }
}
foreach ($x in 'one', 'two', 'two', 'one') { if (-not (Test-Path ".\$x\hemo.exe")) { continue }
  $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\seams-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $url; $env:LOCALAPPDATA = $was; Start-Sleep 5; [Hands]::Restore(); rounds $x $true
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\seams-edge", '--no-first-run', '--no-default-browser-check', '--window-size=960,680', '--window-position=20,20', $url; Start-Sleep 9; rounds 'Edge' $false
Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
