# Where the pointer really is while a page holds the mouse and it goes quickly: a thread writes down each place that Windows says, beside what the page hears. Ours and Edge.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Diagnostics; using System.Linq; using System.Runtime.InteropServices; using System.Threading;
public static class W { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool GetCursorPos(int[] at); [DllImport("user32")] static extern bool GetClipCursor(int[] r);
  [StructLayout(LayoutKind.Sequential)] struct In { public uint kind; public uint zero; public int x, y; public uint data, flags, time; public uint gap; public IntPtr more; }
  [DllImport("user32")] static extern uint SendInput(uint n, In[] a, int size);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  static volatile bool on; static List<string> seen; static Stopwatch w; static Thread t;
  public static void Begin() { seen = new List<string>(); w = Stopwatch.StartNew(); on = true; t = new Thread(() => { int x = -99999, y = 0; var a = new int[2]; while (on) { GetCursorPos(a); if (a[0] != x || a[1] != y) { x = a[0]; y = a[1]; lock (seen) seen.Add(string.Format("{0:0.00}:{1}", w.Elapsed.TotalMilliseconds, x)); } } }); t.Priority = ThreadPriority.Highest; t.Start(); }
  public static void Step(int dx) { lock (seen) seen.Add(string.Format("[{0:0.00} +{1}]", w.Elapsed.TotalMilliseconds, dx)); var a = new In[1]; a[0].x = dx; a[0].flags = 1; SendInput(1, a, Marshal.SizeOf(typeof(In))); }
  public static void Steps(int n, int dx, int ms) { for (int i = 0; i < n; i++) { Step(dx); var s = Stopwatch.StartNew(); while (s.Elapsed.TotalMilliseconds < ms) Thread.Sleep(0); } }
  public static string End() { on = false; t.Join(); var r = new int[4]; GetClipCursor(r); return string.Join(" ", seen) + " | cage " + string.Join(",", r); } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [W]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($who in 'ours', 'edge') { $url = "http://127.0.0.1:8765/jumps.html?who=$who"; if ($who -eq 'ours') { if (-not (Test-Path hemo.exe)) { continue }; Start-Process .\hemo.exe $url } else { Start-Process $edge "--user-data-dir=$env:TEMP\jumps --no-first-run --no-default-browser-check $url" }; Start-Sleep 6; [W]::Hide()
  "the window: $([Hands]::Place())"; hands click 300 400 wait 1500
  # As probe-steps does it: some small steps, a key, and then 30 large ones with the short sleep of hands between them. Every second round nobody looks at the pointer meanwhile.
  foreach ($round in 1..14) { hands by 30 10 wait 60 by -5 7 wait 60; foreach ($i in 1..9) { hands by 1 0 wait 40 }; hands wait 300 type s wait 500; $x = ''; if ($round % 2) { [W]::Begin() }; foreach ($i in 1..30) { hands by 60 0 wait 5 }; hands wait 200; if ($round % 2) { $x = [W]::End() }; hands type s wait 400
    $l = Get-Content $log -Tail 1; "--- $who round $round"; $l; if ($l -match ' -\d' -and $x) { $x } }
  hands key escape wait 300; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
Stop-Process $server -Force; exit 0
