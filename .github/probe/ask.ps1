# Keys pressed while a page changes, as whoever is quick has it: the next address typed right behind Enter, and words to look for right behind a click on a link, for servers that answer after 0, 50 and 200 ms and pages that paint at once or 150 ms later. Does each second address get there, and do letters for the browser go into the page? The build of old/, that of next/, and Edge. Then a page that has Ctrl+K in hand for 400 ms, and one that is busy. ONLY=next: that alone.
$env:ONLY = '91'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class K {
  [StructLayout(LayoutKind.Sequential)] struct Key { public ushort key, scan; public uint flags, time; public IntPtr more; }
  [StructLayout(LayoutKind.Sequential)] struct Mouse { public int x, y; public uint data, flags, time; public IntPtr more; }
  [StructLayout(LayoutKind.Explicit)] struct Either { [FieldOffset(0)] public Key key; [FieldOffset(0)] public Mouse mouse; }
  [StructLayout(LayoutKind.Sequential)] struct Input { public int kind; public Either it; }
  [StructLayout(LayoutKind.Sequential)] public struct Box { public int l, t, r, b; }
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] static extern uint SendInput(uint n, Input[] all, int size); [DllImport("user32")] static extern uint MapVirtualKeyW(uint k, uint how); [DllImport("user32", CharSet = CharSet.Unicode)] static extern short VkKeyScanW(char c);
  [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern IntPtr GetForegroundWindow(); [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetProcessDPIAware();
  static Input One(uint k, bool up) { return new Input { kind = 1, it = new Either { key = new Key { key = (ushort)k, scan = (ushort)MapVirtualKeyW(k, 0), flags = up ? 2u : 0 } } }; }
  /// All at once, as nobody is quicker.
  public static void Press(params int[] keys) { var all = new List<Input>(); foreach (var k in keys) all.Add(One((uint)k, false)); Array.Reverse(keys); foreach (var k in keys) all.Add(One((uint)k, true)); SendInput((uint)all.Count, all.ToArray(), Marshal.SizeOf(typeof(Input))); }
  public static void Type(string text) { foreach (var c in text) { int k = VkKeyScanW(c); if ((k & 0x100) != 0) Press(0x10, k & 0xFF); else Press(k & 0xFF); Thread.Sleep(5); } }
  public static void Click(int x, int y) { SetCursorPos(x, y); Thread.Sleep(40); foreach (var f in new uint[] { 1, 2, 4 }) SendInput(1, new[] { new Input { kind = 0, it = new Either { mouse = new Mouse { flags = f } } } }, Marshal.SizeOf(typeof(Input))); }
  public static string Title(IntPtr w) { var t = new StringBuilder(400); GetWindowTextW(w, t, 400); return t.ToString(); }
  public static IntPtr Find(string kind) { SetProcessDPIAware(); IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind && Title(w) != "") { found = w; return false; } return true; }, IntPtr.Zero); return found; }
  public static void Shot(string file) { var s = System.Windows.Forms.SystemInformation.VirtualScreen; using (var b = new System.Drawing.Bitmap(s.Width, s.Height)) using (var g = System.Drawing.Graphics.FromImage(b)) { g.CopyFromScreen(s.X, s.Y, 0, 0, b.Size); b.Save(file, System.Drawing.Imaging.ImageFormat.Png); } }
  /// Whether the machine itself stands still: a thread that wants to run every 5 ms, and when it didn't for more than 80.
  static readonly List<string> gaps = new List<string>(); public static void Watch() { new Thread(() => { var w = System.Diagnostics.Stopwatch.StartNew(); double last = 0; while (true) { Thread.Sleep(5); var now = w.Elapsed.TotalMilliseconds; if (now - last > 80) lock (gaps) gaps.Add(DateTime.UtcNow.ToString("HH:mm:ss.f") + " " + (int)(now - last) + " ms"); last = now; } }) { IsBackground = true, Priority = ThreadPriority.AboveNormal }.Start(); }
  public static string Stood() { lock (gaps) { var s = gaps.Count == 0 ? "never" : string.Join(", ", gaps.ToArray()); gaps.Clear(); return s; } }
  public static bool Front(IntPtr w) { ShowWindow(w, 9); SetWindowPos(w, IntPtr.Zero, 40, 30, 940, 700, 0x40); for (int i = 0; i < 10 && GetForegroundWindow() != w; i++) { Press(0x12); SetForegroundWindow(w); Thread.Sleep(200); } return GetForegroundWindow() == w; }
}
"@
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
$log = "$PWD\out\hasty.txt"; '' | Set-Content $log -Encoding ascii; $server = Start-Process python ".github\probe\hasty.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "is-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "is-$x" hemo.exe; "$x is $(& ".\is-$x\hemo.exe" --version)" } }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $at = 'http://127.0.0.1:8768'; $n = 0; [K]::Watch()
function name { $script:n++; 'q{0:000}' -f $script:n }
function seen($what) { @(Get-Content $log | Where-Object { $_ -match $what }) }
# When the first line like that was written, in ms, once it is there; for so long somebody waits for it.
function when($what, $ms) { $until = (Get-Date).AddMilliseconds($ms); while ($true) { $l = @(seen $what); if ($l.Count) { return [double]($l[0] -split ' ')[0] * 1000 }; if ((Get-Date) -gt $until) { return 0 }; Start-Sleep -Milliseconds 40 } }
foreach ($who in $(if ($env:ONLY) { $env:ONLY -split ',' } else { 'old', 'next', 'edge' })) {
  $kind = if ($who -eq 'edge') { 'Chrome_WidgetWin_1' } else { 'Hemoglobin' }
  if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\hasty --no-first-run --no-default-browser-check $at/start" } elseif (Test-Path "is-$who") { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\hasty-$who-$n"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\is-$who\hemo.exe" "$at/start"; $env:LOCALAPPDATA = $was } else { continue }
  foreach ($i in 1..60) { Start-Sleep -Milliseconds 250; $w = [K]::Find($kind); if ($w -ne [IntPtr]::Zero -and [K]::Title($w) -match 'start') { break } }; Start-Sleep 2; "=== $who, in front: $([K]::Front($w)), $([K]::Title($w))"
  foreach ($d in 0, 50, 200) { foreach ($p in 0, 150) { $lost = @(); $leaked = @(); $took = @(); $first = 0; $count = 0
    foreach ($wait in 0, 30, 60, 90, 120, 160, 200, 250, 300, 400) { $a = name; $b = name; $count++
      [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 60; [K]::Type("$at/$a.$d.$p"); [K]::Press(0x0D); if ($wait) { Start-Sleep -Milliseconds $wait }; [K]::Press(0x11, 0x4C); [K]::Type("$at/$b"); [K]::Press(0x0D); $two = when "GET /$b\b" 2500; Start-Sleep -Milliseconds 300
      $one = when "GET /$a\b" 0; if ($one) { $first++ }; if ($two) { if ($one) { $took += [int]($two - $one - $wait) } } else { $lost += $wait; if ($lost.Count -eq 1) { [K]::Shot("$PWD\out\$who-$b.png"); "    $b never came: the window says $([K]::Title($w))" } }; $l = seen "SAID /keys/($a|$b)/"; if ($l.Count) { $leaked += "$wait ms: '$($l[-1] -replace '.*/keys/')'" } }
    "  $((Get-Date).ToUniversalTime().ToString('HH:mm:ss')) Ctrl+L right behind Enter, the server answers after $d ms, the page paints $p ms later: $($count - $lost.Count) of $count second addresses got there, $(($took | Sort-Object)[[int][Math]::Floor($took.Count / 2)]) ms later, the slowest after $(($took | Sort-Object)[-1])$(if ($first -lt $count) { ", $first first ones" })$(if ($lost.Count) { ", not those $($lost -join ', ') ms behind it" })$(if ($leaked.Count) { "; INTO THE PAGE went $($leaked -join ', ')" })" } }
  foreach ($d in 0, 200) { foreach ($p in 0, 150) { $leaked = @(); $count = 0
    foreach ($wait in 0, 40, 80, 120, 170, 230, 300) { $a = name; $b = name; $count++
      [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 60; [K]::Type("$at/$a`?$b.$d.$p"); [K]::Press(0x0D); Start-Sleep -Milliseconds 500; [K]::Click(300, 330); if ($wait) { Start-Sleep -Milliseconds $wait }; [K]::Press(0x11, 0x46); [K]::Type('zq'); Start-Sleep -Milliseconds (600 + $d + $p)
      $l = seen "SAID /keys/($a|$b)/"; if ($l.Count) { $leaked += "$wait ms: '$($l[-1] -replace '.*/keys/')'" }; if (-not (seen "GET /$b").Count) { $leaked += "$wait ms: the link didn't open" }; [K]::Press(0x1B); Start-Sleep -Milliseconds 100 }
    "  Ctrl+F and two letters right behind a click on a link, $d and $p ms: $($count - $leaked.Count) of $count right$(if ($leaked.Count) { "; INTO THE PAGE $($leaked -join ', ')" })" } }
  $own = @(); foreach ($i in 1..5) { [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 60; [K]::Type("$at/own"); [K]::Press(0x0D); Start-Sleep -Milliseconds 700; $c = (seen 'SAID /field/').Count; [K]::Press(0x11, 0x4B); [K]::Type('abc'); Start-Sleep -Milliseconds 900; $f = seen 'SAID /field/'; $own += if ($f.Count -gt $c) { $f[$c..($f.Count - 1)] | ForEach-Object { $_ -replace '.*/field/' } | Sort-Object Length | Select-Object -Last 1 } else { 'nothing' } }
  "  a page that has Ctrl+K in hand for 400 ms: its field got $($own -join ', ')"
  $got = 0; foreach ($i in 1..6) { $b = name; [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 60; [K]::Type("$at/busy"); [K]::Press(0x0D); Start-Sleep -Milliseconds (900 + 97 * $i); [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 20; [K]::Type("$at/$b"); [K]::Press(0x0D); Start-Sleep -Milliseconds 1500; if ((seen "GET /$b").Count) { $got++ } }
  "  Ctrl+L and an address over a page that is busy: $got of 6 got there; at the end in front: $([K]::GetForegroundWindow() -eq $w), $([K]::Title($w))"
  foreach ($place in 'plainframe', 'list', 'slowframe', 'busyframe') { $all = foreach ($i in 1..3) { $b = name; [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 60; [K]::Type("$at/$place"); [K]::Press(0x0D); Start-Sleep -Milliseconds 1400; [K]::Click(300, 330); Start-Sleep -Milliseconds 600; if ($i -eq 1) { [K]::Shot("$PWD\out\$who-$place.png") }
      $begun = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds(); [K]::Press(0x11, 0x4C); [K]::Type("$at/$b"); [K]::Press(0x0D); $two = when "GET /$b\b" 12000; if ($two) { [int]($two - $begun) } else { 'never' }; [K]::Press(0x1B); Start-Sleep -Milliseconds 300 }
    "  Ctrl+L and an address over $(@{ plainframe = 'a frame'; list = 'an open list'; slowframe = 'a frame whose document does not come'; busyframe = 'a frame that is busy' }[$place]): there after $($all -join ', ') ms" }
  "  the machine itself stood still for more than 80 ms: $([K]::Stood())"
  Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
Stop-Process $server -Force; exit 0
