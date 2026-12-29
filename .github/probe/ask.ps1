# Somebody drags a text of another program into a page and lets go: does the page get it each time, whatever their hand does at that moment? 20 times each with a hand that trembles, one that is still, one that jerks as it lets go, and one that lets go on its way. The builds in old/ and next/, and Edge. ONLY=next,edge. ONLY='next,edge in a frame': the page that they are dropped into is in a frame of another website.
$env:ONLY = 'next,edge in a frame'
mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @"
using System; using System.Drawing; using System.Text; using System.Threading; using System.Runtime.InteropServices; using System.Windows.Forms;
public static class O {
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e); [DllImport("user32")] static extern bool SetProcessDPIAware();
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint how); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr e);
  public static string Title(IntPtr w) { var t = new StringBuilder(400); GetWindowTextW(w, t, 400); return t.ToString(); }
  public static IntPtr Find(string kind) { SetProcessDPIAware(); IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind && Title(w) != "") { found = w; return false; } return true; }, IntPtr.Zero); return found; }
  public static void Put(IntPtr w) { ShowWindow(w, 9); SetWindowPos(w, IntPtr.Zero, 100, 60, 900, 620, 0x40); keybd_event(18, 0, 0, IntPtr.Zero); keybd_event(18, 0, 2, IntPtr.Zero); SetForegroundWindow(w); Thread.Sleep(400); }
  /// Drags a text into the window, again and again, from a window of another program. hand 0: it trembles by a pixel until it lets go; 1: it is quite still for so many ms; 2: the same, but it jerks by three pixels as it lets go; 3: it lets go in the middle of its way.
  public static void Drags(IntPtr w, string text, int times, int hand, int still) { for (int t = 0; t < times; t++) {
    var form = new Form { Text = "Another program", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(0, 0, 60, 60), TopMost = true };
    form.MouseDown += (o, e) => { form.DoDragDrop(new DataObject(DataFormats.UnicodeText, text + t), DragDropEffects.Copy | DragDropEffects.Link); form.Close(); };
    form.Shown += (o, e) => new Thread(() => { SetCursorPos(30, 30); Thread.Sleep(150); mouse_event(2, 0, 0, 0, IntPtr.Zero);
      for (int i = 1; i <= 25; i++) { SetCursorPos(30 + 470 * i / 25, 30 + 430 * i / 25); mouse_event(1, 0, 0, 0, IntPtr.Zero); Thread.Sleep(8); }
      if (hand == 0) for (int i = 0; i < still / 15; i++) { SetCursorPos(500 + i % 2, 460); mouse_event(1, 0, 0, 0, IntPtr.Zero); Thread.Sleep(15); } else if (hand != 3) Thread.Sleep(still);
      if (hand == 2) SetCursorPos(503, 461); if (hand == 3) SetCursorPos(510, 466); mouse_event(4, 0, 0, 0, IntPtr.Zero); if (hand > 1) { SetCursorPos(505, 462); mouse_event(1, 0, 0, 0, IntPtr.Zero); } }).Start();
    Application.Run(form); Thread.Sleep(250); } }
  /// How often Windows calls DragOver of a window of our own in a second in which the mouse rests, and the longest pause between two calls.
  public static string Calls() { int n = 0; double last = 0, most = 0; var c = System.Diagnostics.Stopwatch.StartNew(); bool on = false;
    var to = new Form { FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(300, 300, 300, 300), TopMost = true, AllowDrop = true }; to.DragEnter += (o, e) => e.Effect = DragDropEffects.Copy;
    to.DragOver += (o, e) => { e.Effect = DragDropEffects.Copy; var now = c.Elapsed.TotalMilliseconds; if (on) { n++; if (last > 0) most = Math.Max(most, now - last); last = now; } };
    var form = new Form { FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(0, 0, 60, 60), TopMost = true }; form.MouseDown += (o, e) => { form.DoDragDrop("x", DragDropEffects.Copy); to.Close(); form.Close(); };
    form.Shown += (o, e) => { to.Show(); new Thread(() => { SetCursorPos(30, 30); Thread.Sleep(300); mouse_event(2, 0, 0, 0, IntPtr.Zero); for (int i = 1; i <= 20; i++) { SetCursorPos(30 + 400 * i / 20, 30 + 400 * i / 20); mouse_event(1, 0, 0, 0, IntPtr.Zero); Thread.Sleep(10); } Thread.Sleep(200); on = true; Thread.Sleep(1000); on = false; mouse_event(4, 0, 0, 0, IntPtr.Zero); }).Start(); };
    Application.Run(form); return n + " calls in a second at rest, the longest pause " + (int)most + " ms"; }
}
"@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption)"; "Windows to a window under a mouse that rests: $([O]::Calls())"
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; $at = 'http://127.0.0.1:8765/over.html'; foreach ($k in 1..100) { try { $null = Invoke-WebRequest $at -UseBasicParsing -TimeoutSec 2; break } catch { Start-Sleep -Milliseconds 200 } }
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "is-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "is-$x" hemo.exe; "$x is $(& ".\is-$x\hemo.exe" --version)" } }
$in = if ($env:ONLY -match 'frame') { 'in=' }; $only = $env:ONLY -replace ' in a frame'; if ($in) { 'the page is in a frame of another website' }
foreach ($who in $(if ($only) { $only -split ',' } else { 'old', 'next', 'edge' })) {
  if ($who -eq 'edge') { $kind = 'Chrome_WidgetWin_1'; Start-Process "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" "--user-data-dir=$env:TEMP\letgo --no-first-run --no-default-browser-check $at`?${in}edge" } else { $kind = 'Hemoglobin'; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\profile-$who"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\is-$who\hemo.exe" "$at`?$in$who"; $env:LOCALAPPDATA = $was }
  Start-Sleep 5; $w = [O]::Find($kind); [O]::Put($w); Start-Sleep 1; "=== $who, in front: '$([O]::Title($w))'"
  foreach ($x in @('a hand that trembles until it lets go', 0, 300), @('one that is still for 300 ms', 1, 300), @('still for a second', 1, 1000), @('still for a second, with a jerk as it lets go', 2, 1000), @('letting go on its way', 3, 0)) { $had = @(Get-Content $log).Count; [O]::Drags($w, 'word ', 20, $x[1], $x[2]); Start-Sleep -Milliseconds 700
    $all = @(Get-Content $log | Select-Object -Skip $had | Where-Object { $_ -match '^### ' }); $new = @($all -notmatch '/outer/'); "  $($x[0]): the page got $(@($new -match '/drop').Count) of 20; it heard enter $(@($new -match '/enter').Count), leave $(@($new -match '/leave').Count) times$(if ($in) { "; the page around it heard $(@($all -match '/outer/enter').Count) enter, $(@($all -match '/outer/drop').Count) drops" })" }
  [Hands]::Shot("$PWD\out\$who.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
Stop-Process $server -Force; exit 0
