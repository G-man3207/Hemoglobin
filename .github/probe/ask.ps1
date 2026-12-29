# What people pull into a page with a hand that moves: files out of the Explorer and of another program, a link, a picture and marked words out of an Edge beside it. Does the page get it each time, and what of it? TIMES each, let go on the way and from a hand that trembles. The builds in old/ and next/, and Edge.
$env:ONLY = 'carry next,edge'
# ONLY='carry next,edge': out of one page of that browser into another one, over its tab and in a second window, and what it hears.
mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @"
using System; using System.Collections.Generic; using System.Drawing; using System.Text; using System.Threading; using System.Runtime.InteropServices; using System.Windows.Forms;
public static class P {
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, uint d, IntPtr e);
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint how); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] static extern void keybd_event(byte k, byte s, uint f, IntPtr e);
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Screen(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
  public static string Title(IntPtr w) { var t = new StringBuilder(400); GetWindowTextW(w, t, 400); return t.ToString(); }
  /// The windows of this kind whose title begins so, the uppermost first.
  public static IntPtr[] Find(string kind, string title) { var all = new List<IntPtr>(); EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind && Title(w) != "" && Title(w).StartsWith(title)) all.Add(w); return true; }, IntPtr.Zero); return all.ToArray(); }
  public static void Put(IntPtr w, int x, int y, int cx, int cy) { ShowWindow(w, 9); SetWindowPos(w, IntPtr.Zero, x, y, cx, cy, 0x40); Front(w); }
  public static void Front(IntPtr w) { keybd_event(18, 0, 0, IntPtr.Zero); keybd_event(18, 0, 2, IntPtr.Zero); SetForegroundWindow(w); Thread.Sleep(400); }
  public static void Keys(params int[] all) { foreach (var k in all) { keybd_event((byte)k, 0, 0, IntPtr.Zero); Thread.Sleep(20); } Array.Reverse(all); foreach (var k in all) { keybd_event((byte)k, 0, 2, IntPtr.Zero); Thread.Sleep(20); } Thread.Sleep(250); }
  /// Where this colour begins on the screen: pages have a small mark, since not every browser tells them where they are.
  public static int[] Mark(int colour) { using (var b = new Bitmap(1920, 1080, System.Drawing.Imaging.PixelFormat.Format32bppRgb)) { using (var g = Graphics.FromImage(b)) g.CopyFromScreen(0, 0, 0, 0, b.Size); var d = b.LockBits(new Rectangle(0, 0, 1920, 1080), System.Drawing.Imaging.ImageLockMode.ReadOnly, b.PixelFormat); var all = new int[1920 * 1080]; Marshal.Copy(d.Scan0, all, 0, all.Length); b.UnlockBits(d); for (int i = 0; i < all.Length; i++) if ((all[i] & 0xFFFFFF) == colour) return new[] { i % 1920, i / 1920 }; return null; } }
  static void At(int x, int y) { SetCursorPos(x, y); mouse_event(1, 0, 0, 0, IntPtr.Zero); }
  public static void Move(int x, int y) { At(x, y); Thread.Sleep(60); At(x + 2, y); Thread.Sleep(60); At(x, y); Thread.Sleep(120); }
  public static void Click(int x, int y) { Move(x, y); mouse_event(2, 0, 0, 0, IntPtr.Zero); mouse_event(4, 0, 0, 0, IntPtr.Zero); Thread.Sleep(250); }
  /// way: places with how many ms the hand stays there, trembling by a pixel. hand 0: it lets go there; 1: on its way, still moving; 2: after 400 ms of quite still.
  static void Go(int x, int y, int[] way, int hand) {
    for (int k = 0; k + 2 < way.Length; k += 3) { int tx = way[k], ty = way[k + 1], n = Math.Max(12, (Math.Abs(tx - x) + Math.Abs(ty - y)) / 25);
      for (int i = 1; i <= n; i++) { At(x + (tx - x) * i / n, y + (ty - y) * i / n); Thread.Sleep(8); }
      x = tx; y = ty; for (int i = 0; i < way[k + 2] / 15; i++) { At(x + i % 2, y); Thread.Sleep(15); } }
    if (hand == 2) Thread.Sleep(400);
    if (hand == 1) SetCursorPos(x + 9, y + 5);
    mouse_event(4, 0, 0, 0, IntPtr.Zero); if (hand == 1) At(x + 15, y + 8); }
  public static void Pull(int x, int y, int[] way, int hand) { At(x, y); Thread.Sleep(120); At(x + 1, y); Thread.Sleep(60); mouse_event(2, 0, 0, 0, IntPtr.Zero); Thread.Sleep(90); for (int i = 1; i <= 7; i++) { At(x + 1 + 3 * i, y + i); Thread.Sleep(16); } Thread.Sleep(60); Go(x + 22, y + 7, way, hand); }
  /// The same out of a window of our own.
  public static string Give(string[] files, int[] way, int hand) { string said = "?"; var form = new Form { Text = "Another program", FormBorderStyle = FormBorderStyle.None, StartPosition = FormStartPosition.Manual, Bounds = new Rectangle(0, 0, 60, 60), TopMost = true };
    form.MouseDown += (o, e) => { said = form.DoDragDrop(new DataObject(DataFormats.FileDrop, files), DragDropEffects.Copy | DragDropEffects.Link).ToString(); form.Close(); };
    form.Shown += (o, e) => new Thread(() => { At(30, 30); Thread.Sleep(150); mouse_event(2, 0, 0, 0, IntPtr.Zero); Go(30, 30, way, hand); }).Start(); Application.Run(form); return said; }
}
"@
[Hands]::Sharp(); "$((Get-CimInstance Win32_OperatingSystem).Caption), the screen: $([P]::Screen(1920, 1080))"; Start-Sleep 2; $clock = [Diagnostics.Stopwatch]::StartNew()
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; $site = 'http://127.0.0.1:8765'; foreach ($k in 1..100) { try { $null = Invoke-WebRequest "$site/to.html" -UseBasicParsing -TimeoutSec 2; break } catch { Start-Sleep -Milliseconds 200 } }
mkdir C:\give -Force | Out-Null; 'one' | Set-Content C:\give\one.txt -NoNewline; 'two words' | Set-Content 'C:\give\two words.txt' -NoNewline
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "is-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "is-$x" hemo.exe; "$x is $(& ".\is-$x\hemo.exe" --version)" } }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; function kind($who) { if ($who -eq 'edge') { 'Chrome_WidgetWin_1' } else { 'Hemoglobin' } }
function start-one($who, $name, [string[]]$rest) { if ($who -eq 'edge') { Start-Process $edge (@("--user-data-dir=$env:TEMP\pulls-$name", '--no-first-run', '--no-default-browser-check') + $rest) } else { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\profile-$who-$name"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process ".\is-$who\hemo.exe" $rest; $env:LOCALAPPDATA = $was } }
function lines { @(Get-Content $log -Encoding utf8 | Where-Object { $_ -match '^### ' } | ForEach-Object { $_ -replace '^### /' }) }
function until($what, $ms = 12000) { $c = [Diagnostics.Stopwatch]::StartNew(); while ($c.ElapsedMilliseconds -lt $ms) { if (& $what) { return $true }; Start-Sleep -Milliseconds 100 }; $false }
function window($kind, $title) { $null = until { [P]::Find($kind, $title).Count }; [P]::Find($kind, $title)[0] }
# Where the page begins on the screen, by its mark.
function place($colour, $x, $y) { [P]::Move($x, $y); $m = $null; $null = until { $script:m = [P]::Mark($colour); $script:m } 4000; if ($script:m) { @(($script:m[0] - 300), ($script:m[1] - 6)) } else { 'THE PAGE HAS NO MARK ON THE SCREEN' | Out-Host; @(0, 0) } }
$from = 0x0a85fd; $into = 0xfd0a85
$rows = [ordered]@{ link = @(80, 44); picture = @(60, 105); words = @(75, 184); card = @(100, 243) }
$only = $env:ONLY; $carry = $only -match '^carry ?'; $only = $only -replace '^carry ?'
if (-not $carry) {
  $TIMES = 10; start-one 'edge' 'source' @("$site/from.html?from"); $src = window (kind 'edge') 'From'; [P]::Put($src, 0, 60, 900, 640); $null = until { (lines) -match '^from/ready' }; $f = place $from 400 500; "Edge's page to pull from begins at $f"
  Start-Process explorer.exe C:\give; $folder = window 'CabinetWClass' ''; [P]::Put($folder, 0, 720, 900, 340); Start-Sleep 1
  $root = [System.Windows.Automation.AutomationElement]::FromHandle($folder); $item = $null; $null = until { $script:item = $root.FindFirst('Descendants', (New-Object System.Windows.Automation.AndCondition (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ControlTypeProperty), ([System.Windows.Automation.ControlType]::ListItem)), (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty), 'one.txt'))); $script:item }; if (-not $item) { $item = $root.FindFirst('Descendants', (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty), 'one')) }
  $r = $item.Current.BoundingRectangle; "the Explorer has one.txt at $r"
  foreach ($who in $(if ($only) { $only -split ',' } else { 'old', 'next', 'edge' })) { "=== into $who after $([int]$clock.Elapsed.TotalSeconds) s"; $kind = kind $who
    start-one $who 'target' @("$site/to.html?$who"); $w = window $kind 'To'; [P]::Put($w, 920, 60, 960, 760); $null = until { (lines) -match "^$who/ready" }; $t = place $into 1400 700; $aim = @(($t[0] + 400), ($t[1] + 130)); [Hands]::Shot("$PWD\out\$who-begin.png")
    foreach ($what in 'file of a program', 'two files of the Explorer', 'link', 'picture', 'words') { foreach ($hand in 1, 0) { $got = 0; $elsewhere = 0; $heard = @{}
      foreach ($k in 1..$TIMES) { $had = (lines).Count; $way = @($aim[0], $aim[1], $(if ($hand) { 0 } else { 300 }))
        if ($what -match 'program') { $null = [P]::Give(@('C:\give\one.txt'), $way, $hand) }
        elseif ($what -match 'Explorer') { [P]::Front($folder); [P]::Click([int]($r.X + 30), [int]($r.Y + $r.Height / 2)); [P]::Keys(17, 65); [P]::Pull([int]($r.X + 30), [int]($r.Y + $r.Height / 2), $way, $hand) }
        else { [P]::Front($src); [P]::Pull($f[0] + $rows[$what][0], $f[1] + $rows[$what][1], $way, $hand) }
        $null = until { @(lines | Select-Object -Skip $had) -match "^$who/drop" } 900; $new = @(lines | Select-Object -Skip $had) -match "^$who/drop"; if ($new) { $got++; $heard[[string]($new[0] -replace '^[^/]*/')] += 1 }
        $away = $false; foreach ($i in 1..4) { if ([P]::Title($w) -match '^To\b') { break }; $away = $true; [P]::Front($w); [P]::Keys(17, 87) }; if ($away) { $elsewhere++ } }
      "  $what, $(if ($hand) { 'let go on the way' } else { 'let go by a hand that trembles' }): the page got $got of $TIMES$(if ($elsewhere) { ", $elsewhere opened elsewhere" })"; if ($hand -eq 0 -or $heard.Count -gt 1) { foreach ($h in $heard.Keys) { "      $($heard[$h]) x $h" } } } }
    [Hands]::Shot("$PWD\out\$who-end.png"); Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; if ($who -eq 'edge') { foreach ($e in [P]::Find($kind, 'To')) { [P]::Front($e); [P]::Keys(18, 115) } }; Start-Sleep 1 } }
if ($carry) { foreach ($who in $(if ($only) { $only -split ',' } else { 'next', 'edge' })) { $kind = kind $who; "=== out of one page of $who into another, after $([int]$clock.Elapsed.TotalSeconds) s"
  foreach ($route in 'over its tab', 'a second window') { $n = "$who$(if ($route -match 'tab') { 'tab' } else { 'win' })"
    start-one $who $n @("$site/to.html?to-$n"); $w = window $kind 'To'; [P]::Put($w, 920, 60, 960, 760); $null = until { (lines) -match "^to-$n/ready" }; $t = place $into 1400 700
    if ($route -match 'tab') { [P]::Front($w); start-one $who $n @("$site/from.html?from-$n") } else { [P]::Keys(17, 78); $null = until { [P]::Find($kind, '').Count -gt 1 }; Start-Sleep 1; $new = @([P]::Find($kind, '') | Where-Object { $_ -ne $w })[0]; [P]::Put($new, 0, 60, 900, 760); [P]::Keys(17, 76); [Hands]::Do(@('type', "$site/from.html?from-$n", 'key', 'enter')) }
    $src = window $kind 'From'; $null = until { (lines) -match "^from-$n/ready" }; if ($route -match 'tab') { [P]::Front($src); $f = place $from 1400 700 } else { $f = place $from 400 700 }; "  ${route}: from $f to $t"; [Hands]::Shot("$PWD\out\$n-begin.png")
    foreach ($what in $rows.Keys) { foreach ($spot in @('the page', 130), @('a text area', 310), @('an editor', 400)) { foreach ($hand in $(if ($spot[1] -eq 130) { 1, 1, 1, 0, 0 } else { 2 })) { $had = (lines).Count; $aim = @(($t[0] + 400), ($t[1] + $spot[1]), $(if ($hand -eq 1) { 0 } else { 300 }))
      if ($route -match 'tab') { $tabs = @(1040, 80, 1100); if ([P]::Title($src) -notmatch '^From') { [P]::Front($src); [P]::Keys(17, 50); Start-Sleep -Milliseconds 300 }; $aim = $tabs + $aim } else { [P]::Front($src) }
      [P]::Pull($f[0] + $rows[$what][0], $f[1] + $rows[$what][1], $aim, $hand); Start-Sleep -Milliseconds 900; $new = @(lines | Select-Object -Skip $had); $said = @($new -match "^to-$n/(drop|area|edit)" -replace '^[^/]*/'); $end = @($new -match "^from-$n/end" -replace '^[^/]*/end ')
      "    $what into $($spot[0]), hand ${hand}: $(if ($said) { $said -join ' AND ' } else { "NOTHING, in front '$([P]::Title($w))'" })$(if ($end) { " (the first page: $end)" })"; if (-not $said) { [Hands]::Shot("$PWD\out\$n-$what-$($spot[1])-$hand.png") }
      foreach ($i in 1..4) { if ([P]::Title($w) -match '^(To|From)\b') { break }; [P]::Front($w); [P]::Keys(17, 87) } } } }
    [Hands]::Shot("$PWD\out\$n-end.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } } }
Stop-Process $server -Force; exit 0
