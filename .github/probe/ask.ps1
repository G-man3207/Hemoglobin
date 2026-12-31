# DOES A MOUSE THAT RESTS "MOVE" when another window comes, goes or slides above it, as the blue frame of Narrator does at each key? What a page hears of that (mousemove at the same place, mouseleave), and whether the arrows still go through the menu of the right button while the mouse rests over it. old/, next/, Edge and Chrome; at the end with the real Narrator.
$env:ONLY = 'links'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'; Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing 'using System; using System.Drawing; using System.Runtime.InteropServices; using System.Text; using System.Windows.Forms;
public class Veil : Form { static int more; protected override CreateParams CreateParams { get { var p = base.CreateParams; p.ExStyle |= 0x80000 | 8 | 0x8000000 | 0x80 | more; return p; } } protected override bool ShowWithoutActivation { get { return true; } }
  public Veil() { FormBorderStyle = FormBorderStyle.None; BackColor = Color.Blue; Opacity = 0.4; ShowInTaskbar = false; StartPosition = FormStartPosition.Manual; TopMost = true; }
  [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e); [DllImport("user32")] static extern IntPtr GetForegroundWindow(); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  public static string Title() { var t = new StringBuilder(400); GetWindowTextW(GetForegroundWindow(), t, 400); return t.ToString(); }
  public static void Click() { mouse_event(2, 0, 0, 0, UIntPtr.Zero); Rest(40); mouse_event(4, 0, 0, 0, UIntPtr.Zero); }
  public static void Wheel(int by) { mouse_event(0x800, 0, 0, by, UIntPtr.Zero); }
  public static void Rest(int ms) { var until = DateTime.Now.AddMilliseconds(ms); do { Application.DoEvents(); System.Threading.Thread.Sleep(5); } while (DateTime.Now < until); }
  public static void To(int x, int y) { var b = Screen.PrimaryScreen.Bounds; mouse_event(0x8001, (int)((x * 65536L + b.Width - 1) / b.Width), (int)((y * 65536L + b.Height - 1) / b.Height), 0, UIntPtr.Zero); Rest(60); }
  static Veil one;
  static Veil New(bool through) { more = through ? 0x20 : 0; return new Veil(); }
  // It comes and goes so many times.
  public static void Flicker(int x, int y, int w, int h, int times, bool through) { for (int i = 0; i < times; i++) { using (var v = New(through)) { v.Bounds = new Rectangle(x, y, w, h); v.Show(); v.Bounds = new Rectangle(x, y, w, h); Rest(100); } Rest(100); } }
  // One frame that goes from place to place, as that of a reader. Without a width it goes away.
  public static void Slide(int x, int y, int w, int h) { if (w == 0) { if (one != null) one.Dispose(); one = null; return; } if (one == null) { one = New(true); one.Show(); } one.Bounds = new Rectangle(x, y, w, h); Rest(100); } }'
$server = Start-Process python '.github\probe\still.py' -PassThru -WindowStyle Hidden; $at = 'http://127.0.0.1:8765/still.html'; foreach ($i in 1..60) { & "$env:SystemRoot\System32\curl.exe" -s -o NUL $at; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep -Milliseconds 500 }
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; $asks = @(Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue); if ($asks) { $asks | Stop-Process -Force; Start-Sleep 4; [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep 1 }
function focus { try { $e = [System.Windows.Automation.AutomationElement]::FocusedElement; "$($e.Current.Name)" } catch { '?' } }
function counts { if ([Veil]::Title() -match 'moves (\d+) same (\d+) left (\d+)') { [int]$Matches[1], [int]$Matches[2], [int]$Matches[3] } else { 0, 0, 0 } }
function heard($what, $do) { $a = counts; & $do; [Veil]::Rest(300); $b = counts; "  $what`: $($b[0] - $a[0]) moves, $($b[1] - $a[1]) of them at the same place, left $($b[2] - $a[2]) times" }
function keys($k) { [Hands]::Do(@('key', $k)); [Veil]::Rest(250) }
# The menu of the right button by the keyboard, with the mouse over where it comes.
function menu($what, $veil) { [Veil]::To($x0 + 560, $y0 + 330); keys 'f5'; [Veil]::Rest(1500); keys 'tab'; [Veil]::To($x0 + 130, $y0 + 150); keys 'shift+f10'; [Veil]::Rest(400); $all = @(); foreach ($i in 1..5) { if ($veil) { [Veil]::Slide($x0 + 20, $y0 + 60 + 25 * $i, 200, 28) }; keys 'down'; if ($veil) { [Veil]::Slide($x0 + 20, $y0 + 62 + 25 * $i, 200, 28) }; [Veil]::Rest(250); $all += "$(focus)" }; [Hands]::Shot("$PWD\out\$who-$what.png"); if ($veil) { [Veil]::Slide(0, 0, 0, 0) }; keys 'escape'; keys 'escape'; "  $what, five times Down: $($all -join ' | ')" }
function start_it($who) {
  if ($who -in 'edge', 'chrome') { $exe = if ($who -eq 'edge') { "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" } else { 'C:\Program Files\Google\Chrome\Application\chrome.exe' }; Start-Process $exe "--user-data-dir=$PWD\d-$who-$(Get-Random)", '--no-first-run', '--no-default-browser-check', '--window-position=20,20', '--window-size=980,640', $at; Start-Sleep 9; $w = Get-Process msedge, chrome -ErrorAction SilentlyContinue | Where-Object MainWindowTitle | Select-Object -First 1; if ($w) { $null = (New-Object -ComObject WScript.Shell).AppActivate($w.Id) }; "=== $who" }
  else { $zip = Get-ChildItem $who -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { $script:none = $true; return }; mkdir "p-$who" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$who"; "=== ${who}: $(& "p-$who\hemo.exe" --version)"; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\d-$who-$(Get-Random)"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process "p-$who\hemo.exe" $at; $env:LOCALAPPDATA = $was; Start-Sleep 6; [Hands]::Restore(); Start-Sleep 1 }
  [Veil]::To(500, 400); [Veil]::To(505, 405); [Veil]::Rest(300); if ([Veil]::Title() -match 'off (-?\d+),(-?\d+)') { $script:x0 = [int]$Matches[1]; $script:y0 = [int]$Matches[2] } else { "  nothing heard of the mouse: $([Veil]::Title())"; $script:x0 = 60; $script:y0 = 160 } }
# ONLY=rows: the other side of it: is the row under a mouse that rests lit after the wheel, after a change of the page, when the window comes back to the front, and so on?
function row($what) { foreach ($i in 1..12) { [Veil]::Rest(150); $t = [Veil]::Title(); if ($t -match 'lit (\S+) under (\S+) moves (\d+) overs (\d+)') { $lit, $under, $moves = $Matches[1], $Matches[2], $Matches[3]; if ($lit -eq $under -and $i -gt 5) { break } } else { $lit = $under = $moves = '?' } }; "  $what`: $(if ($lit -eq $under -and $lit -notin 'none', '?') { "row $lit is lit" } else { "NOT RIGHT: lit $lit, under the mouse $under ($t)" }), $moves moves" }
function front { $n = if ($who -in 'edge', 'chrome') { 'msedge', 'chrome' } else { 'hemo' }; $w = Get-Process $n -ErrorAction SilentlyContinue | Where-Object MainWindowTitle | Select-Object -First 1; if ($w) { $null = (New-Object -ComObject WScript.Shell).AppActivate($w.Id) } else { [Hands]::Restore() } }
function stopped { Get-Process hemo, msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 2 }
# ONLY=links: a click leads to a page that has a link at the same place: is that lit while the mouse rests, and how soon? Also after F5 and Alt+Left.
if ($env:ONLY -eq 'links') {
  $at = 'http://127.0.0.1:8765/link.html'
  foreach ($who in 'old', 'next', 'edge', 'chrome') {
    $none = $false; start_it $who; if ($none) { continue }; [Veil]::To($x0 + 300, $y0 + 210); [Veil]::Rest(700); "  at first: $([Veil]::Title())"
    foreach ($i in 1..5) { [Veil]::Click(); [Veil]::Rest(2000); "  after click $i`: $([Veil]::Title())" }
    keys 'f5'; [Veil]::Rest(2000); "  after F5: $([Veil]::Title())"; keys 'alt+left'; [Veil]::Rest(2000); "  after Alt+Left: $([Veil]::Title())"; keys 'ctrl+t'; [Veil]::Rest(1200); keys 'ctrl+w'; [Veil]::Rest(1500); "  a new tab, and that closed: $([Veil]::Title())"
    [Hands]::Shot("$PWD\out\$who-links.png"); stopped }
  Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0 }
if ($env:ONLY -eq 'rows') {
  $at = 'http://127.0.0.1:8765/rows.html'
  foreach ($who in 'old', 'next', 'edge') {
    $none = $false; start_it $who; if ($none) { continue }; [Veil]::To($x0 + 300, $y0 + 210); [Veil]::Rest(500); row 'the mouse came and rests'
    foreach ($i in 1..3) { [Veil]::Wheel(-120); [Veil]::Rest(120) }; [Veil]::Rest(900); row 'three notches of the wheel'
    [Veil]::Wheel(120); [Veil]::Rest(900); row 'one back'
    keys 'a'; row 'the page puts 100 pixels above'
    keys 'b'; row 'and takes them away'
    keys 'pagedown'; [Veil]::Rest(700); row 'Page Down'
    $note = Start-Process notepad -PassThru; Start-Sleep 2; [System.Windows.Forms.SendKeys]::SendWait('% x'); [Veil]::Rest(900); front; [Veil]::Rest(700); row 'another window lay over it, and it comes to the front'
    keys 'alt+tab'; [Veil]::Rest(900); keys 'alt+tab'; [Veil]::Rest(700); row 'Alt+Tab away and back'
    keys 'win+d'; [Veil]::Rest(900); keys 'win+d'; [Veil]::Rest(900); front; [Veil]::Rest(500); row 'the desktop showed, and it comes back'; Stop-Process $note -Force -ErrorAction SilentlyContinue; [Veil]::Rest(400); front
    keys 'f5'; [Veil]::Rest(1500); row 'loaded again'
    keys 'ctrl+t'; [Veil]::Rest(900); keys 'ctrl+w'; [Veil]::Rest(900); row 'a new tab, and that closed'
    keys 'shift+f10'; [Veil]::Rest(500); keys 'escape'; [Veil]::Rest(500); row 'a menu, and Escape'
    [Veil]::Flicker($x0 + 240, $y0 + 170, 200, 100, 3, $false); row 'a window that takes the mouse came and went three times'
    [Veil]::Slide($x0 + 240, $y0 + 170, 200, 100); [Veil]::Slide(0, 0, 0, 0); row 'a frame came and went'
    [Hands]::Shot("$PWD\out\$who-rows.png"); stopped }
  Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0 }
foreach ($who in 'old', 'next', 'edge', 'chrome') {
  $none = $false; start_it $who; if ($none) { continue }; $x = $x0 + 400; $y = $y0 + 250; [Veil]::To($x, $y); [Veil]::Rest(700)
  heard 'nothing happens for two seconds' { [Veil]::Rest(2000) }
  heard 'a frame that clicks go through comes and goes above it, 10 times' { [Veil]::Flicker($x - 60, $y - 40, 200, 100, 10, $true) }
  heard 'the same beside it, 10 times' { [Veil]::Flicker($x + 100, $y - 40, 100, 100, 10, $true) }
  heard 'such a frame slides 20 times' { foreach ($i in 1..20) { [Veil]::Slide($x - 150 + 10 * $i, $y - 20, 100, 40) }; [Veil]::Slide(0, 0, 0, 0) }
  heard 'a window that takes the mouse comes and goes above it, 10 times' { [Veil]::Flicker($x - 60, $y - 40, 200, 100, 10, $false) }
  heard 'Tab, 6 times' { foreach ($i in 1..6) { keys 'tab' } }
  menu 'menu' $false; menu 'menu under a frame' $true; stopped }
# The real one. The first time it has a window of its own to show, somewhere in between.
Start-Process narrator; [Veil]::Rest(25000); [System.Windows.Forms.SendKeys]::SendWait('{ENTER}'); [Veil]::Rest(1000); Get-Process Narrator, *narrator* -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
foreach ($who in 'old', 'next', 'edge') {
  $none = $false; start_it $who; if ($none) { continue }; Start-Process narrator; [Veil]::Rest(9000); Get-Process *narratorhome* -ErrorAction SilentlyContinue | Stop-Process; if ($who -ne 'edge') { [Hands]::Restore() } else { $w = Get-Process msedge -ErrorAction SilentlyContinue | Where-Object MainWindowTitle | Select-Object -First 1; if ($w) { $null = (New-Object -ComObject WScript.Shell).AppActivate($w.Id) } }; [Veil]::Rest(1500); '  with Narrator:'
  [Veil]::To($x0 + 400, $y0 + 250); [Veil]::Rest(700); heard 'nothing happens for two seconds' { [Veil]::Rest(2000) }; heard 'Tab, 6 times' { foreach ($i in 1..6) { keys 'tab'; [Veil]::Rest(400) } }; menu 'menu with Narrator' $false
  Get-Process Narrator, *narrator* -ErrorAction SilentlyContinue | Stop-Process -Force; stopped }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
