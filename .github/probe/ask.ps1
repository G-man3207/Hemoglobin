# The next address typed 0 to 25 ms behind the Enter of the one before, 15 times each, all by one thread that waits to the tenth of a millisecond: does each get there, whole? What the window says of those that don't. Two builds in turns, old/ and next/. ONLY=next,next: only these, 0 to 3 ms behind it. A picture of the window for each that is lost.
$env:ONLY = 'old,next,old,next'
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
  /// To the tenth of a millisecond, which Sleep has not.
  public static void Wait(double ms) { var w = System.Diagnostics.Stopwatch.StartNew(); while (w.Elapsed.TotalMilliseconds < ms) Thread.SpinWait(20); }
  /// An address, Enter, and so much later the next one: all by one thread, with nothing of PowerShell in between.
  public static void Two(string one, string two, double ms, double each) { Type(one); Press(0x0D); Wait(ms); Press(0x11, 0x4C); foreach (var c in two) { int k = VkKeyScanW(c); if ((k & 0x100) != 0) Press(0x10, k & 0xFF); else Press(k & 0xFF); Wait(each); } Press(0x0D); }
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
$at = 'http://127.0.0.1:8768'; $n = 0; [K]::Watch(); function name { $script:n++; 'q{0:0000}' -f $script:n }
function there($what, $ms) { $until = (Get-Date).AddMilliseconds($ms); while ($true) { if (@(Get-Content $log | Where-Object { $_ -match $what }).Count) { return $true }; if ((Get-Date) -gt $until) { return $false }; Start-Sleep -Milliseconds 20 } }
foreach ($who in $(if ($env:ONLY) { $env:ONLY -split ',' } else { 'old', 'next', 'old', 'next' })) {
  if (-not (Test-Path "is-$who")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\keen-$who-$n"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\is-$who\hemo.exe" "$at/start"; $env:LOCALAPPDATA = $was
  foreach ($i in 1..60) { Start-Sleep -Milliseconds 250; $w = [K]::Find('Hemoglobin'); if ($w -ne [IntPtr]::Zero -and [K]::Title($w) -match 'start') { break } }; Start-Sleep 2; "=== $who, in front: $([K]::Front($w)), $([K]::Title($w))"; $sum = 0; $all = 0
  foreach ($ms in $(if ($env:ONLY) { 0, 1, 2, 3, 0, 1, 2, 3 } else { 0, 2, 4, 7, 11, 16, 25 })) { $lost = @(); foreach ($i in 1..15) { $a = name; $b = name; [K]::Press(0x11, 0x4C); Start-Sleep -Milliseconds 60; [K]::Two("$at/$a.0.0", "$at/$b", $ms, 3); $all++
      if (-not (there "GET /$b\b" 1200)) { $sum++; $lost += "$b as " + ([K]::Title($w) -replace '^Can.t open ' -replace ' . Hemoglobin$'); [K]::Shot("$PWD\out\$who-$b.png") } }
    "  $ms ms behind Enter: $(15 - $lost.Count) of 15 second addresses got there$(if ($lost.Count) { '; not: ' + ($lost -join ' | ') })" }
  "  ${who}: $sum of $all lost; the machine itself stood still for more than 80 ms: $([K]::Stood())"; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
Stop-Process $server -Force; exit 0
