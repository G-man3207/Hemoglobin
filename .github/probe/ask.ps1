# A file or a text of another program, held over a tab that lies behind: does that tab come to the front, after how long, does its page get what is dropped, and does nothing happen when it only goes past? Ours (next/) and Edge. ONLY=ours or edge.
$env:ONLY = 'ours'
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
  /// Drags files or a text from a window of another program: at each place (x, y from the window's corner) it stays for so many ms, trembling as a hand does. Says when the title of the window changed.
  public static string Drag(IntPtr w, string[] files, string text, int[] way) {
    var said = new StringBuilder(); var form = new Form { Text = "Another program", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(0, 0, 60, 60), TopMost = true };
    var data = files == null ? new DataObject(DataFormats.UnicodeText, text) : new DataObject(DataFormats.FileDrop, files);
    form.MouseDown += (o, e) => { said.Append("; effect " + form.DoDragDrop(data, DragDropEffects.Copy | DragDropEffects.Link)); form.Close(); };
    form.Shown += (o, e) => new Thread(() => {
      int x = 30, y = 30; SetCursorPos(x, y); Thread.Sleep(300); mouse_event(2, 0, 0, 0, IntPtr.Zero); var was = Title(w);
      for (int k = 0; k + 2 < way.Length; k += 3) { int tx = 100 + way[k], ty = 60 + way[k + 1];
        for (int i = 1; i <= 12; i++) { SetCursorPos(x + (tx - x) * i / 12, y + (ty - y) * i / 12); mouse_event(1, 0, 0, 0, IntPtr.Zero); Thread.Sleep(8); }
        x = tx; y = ty; var c = System.Diagnostics.Stopwatch.StartNew(); int n = 0;
        while (c.ElapsedMilliseconds < way[k + 2]) { SetCursorPos(x + n++ % 2, y); mouse_event(1, 0, 0, 0, IntPtr.Zero); Thread.Sleep(15); var now = Title(w); if (now != was) { lock (said) said.Append((said.Length > 0 ? ", " : "") + "'" + now.Split(' ')[0] + "' in front after " + c.ElapsedMilliseconds + " ms at place " + (k / 3 + 1)); was = now; } } }
      mouse_event(4, 0, 0, 0, IntPtr.Zero);
    }).Start();
    Application.Run(form); return said.Length == 0 ? "nothing" : said.ToString();
  }
}
"@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption)"; $log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; $at = 'http://127.0.0.1:8765/over.html'
'one' | Set-Content out\one.txt -NoNewline; 'two words' | Set-Content 'out\two words.txt' -NoNewline; $files = @("$PWD\out\one.txt", "$PWD\out\two words.txt")
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(& .\hemo.exe --version)"
foreach ($k in 1..100) { try { $null = Invoke-WebRequest $at -UseBasicParsing -TimeoutSec 2; break } catch { Start-Sleep -Milliseconds 200 } }
# Two tabs, some 230 wide each: A behind at the left, B in front. Each time anew, as what a page doesn't take opens in tabs.
$ways = [ordered]@{ 'straight into the page in front' = @(400, 400, 400); 'by way of its own tab' = @(340, 20, 300, 400, 400, 400); 'quickly past the tab behind' = @(120, 20, 100, 400, 400, 400); 'held over the tab behind' = @(120, 20, 1500, 400, 400, 400); 'the same, and long over its page' = @(120, 20, 1500, 400, 400, 2000); 'a text, held over the tab behind' = @(120, 20, 1500, 400, 400, 400); 'let go on the tab behind' = @(120, 20, 1500) }
foreach ($who in $(if ($env:ONLY) { $env:ONLY } else { 'ours', 'edge' })) { "=== $who"; $n = 0
  if ($who -eq 'ours') { $kind = 'Hemoglobin'; $exe = '.\hemo.exe'; $own = @() } else { $kind = 'Chrome_WidgetWin_1'; $exe = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $own = @("--user-data-dir=$env:TEMP\over", '--no-first-run', '--no-default-browser-check') }
  foreach ($name in $ways.Keys) { $n++; if ($who -eq 'ours') { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\profile-$n"; mkdir $env:LOCALAPPDATA -Force | Out-Null }
    Start-Process $exe ($own + "$at`?A$n"); Start-Sleep 3; Start-Process $exe ($own + "$at`?B$n"); Start-Sleep 2; if ($who -eq 'ours') { $env:LOCALAPPDATA = $was }; $w = [O]::Find($kind); [O]::Put($w); Start-Sleep 1; if ($n -eq 1) { [Hands]::Shot("$PWD\out\$who-0.png") }
    $had = @(Get-Content $log).Count; $said = if ($name -match 'a text') { [O]::Drag($w, $null, 'some words', $ways[$name]) } else { [O]::Drag($w, $files, $null, $ways[$name]) }; Start-Sleep -Milliseconds 1200; [Hands]::Shot("$PWD\out\$who-$n.png")
    "  ${name}: $said; at the end '$([O]::Title($w))': $((Get-Content $log | Select-Object -Skip $had | Where-Object { $_ -match '^### ' } | ForEach-Object { $_ -replace '^### /' }) -join ', ')"
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep -Milliseconds 700 } }
Stop-Process $server -Force; exit 0
