# Somebody works in another program, and a page in the window behind asks something: does its button in the task bar flash, or does the window come to the front? Ours beside Edge, by the hook that the task bar itself uses.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Drawing, System.Windows.Forms @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Threading; using System.Windows.Forms;
public class Ear : Form {
  [DllImport("user32")] static extern bool RegisterShellHookWindow(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern uint RegisterWindowMessageW(string s); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  static uint hook; static System.Diagnostics.Stopwatch clock = System.Diagnostics.Stopwatch.StartNew(); public static List<string> All = new List<string>(); public static bool Ready;
  protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); hook = RegisterWindowMessageW("SHELLHOOK"); Ready = RegisterShellHookWindow(Handle); }
  public static string Of(IntPtr w) { var k = new StringBuilder(200); GetClassNameW(w, k, 200); var t = new StringBuilder(200); GetWindowTextW(w, t, 200); return k + " '" + t + "'"; }
  protected override void WndProc(ref Message m) { if (m.Msg == hook) { int what = m.WParam.ToInt32() & 0xFFFF; if (what == 0x8006 || what == 0x8004 || what == 4) lock (All) All.Add(clock.ElapsedMilliseconds + " " + (what == 0x8006 ? "FLASHES " : "in front ") + Of(m.LParam)); } base.WndProc(ref m); }
  public static void Listen() { var t = new Thread(() => { var f = new Ear { ShowInTaskbar = false, FormBorderStyle = FormBorderStyle.None, Size = new System.Drawing.Size(1, 1), StartPosition = FormStartPosition.Manual, Location = new System.Drawing.Point(-5000, -5000) }; Application.Run(f); }); t.SetApartmentState(ApartmentState.STA); t.IsBackground = true; t.Start(); }
  public static long Now() { return clock.ElapsedMilliseconds; }
  public static string Since(long from) { lock (All) { var o = new List<string>(); foreach (var x in All) if (long.Parse(x.Split(' ')[0]) >= from) { var i = x.IndexOf(' '); o.Add((long.Parse(x.Substring(0, i)) - from) + x.Substring(i)); } return o.Count == 0 ? "nothing" : string.Join(" | ", o); } }
}
"@
[Hands]::Sharp(); [Ear]::Listen(); Start-Sleep 2; "the ear is ready: $([Ear]::Ready)"
$site = '.github\probe\site'; mkdir $site -Force | Out-Null; @'
<!doctype html><title>asks</title><h1>It asks later</h1><script>
const what = location.hash.slice(1); setTimeout(() => { document.title = 'asks now'
  if (what === 'alert') alert('Hello'); if (what === 'confirm') confirm('Really?'); if (what === 'prompt') prompt('Your name?'); if (what === 'focus') focus()
  if (what === 'place') navigator.geolocation.getCurrentPosition(() => {}, () => {}); if (what === 'notice') Notification.requestPermission(); if (what === 'camera') navigator.mediaDevices.getUserMedia({ audio: true }).catch(() => {})
  if (what === 'file') { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob(['x'.repeat(1e6)])); a.download = 'a.bin'; a.click() } if (what === 'print') print() }, 9000)
</script>
'@ | Set-Content "$site\asks.html" -Encoding utf8; $server = Start-Process python "-m http.server 8765 --bind 127.0.0.1 --directory $site" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($what in 'alert', 'confirm', 'prompt', 'focus', 'place', 'notice', 'camera', 'file', 'print') { foreach ($who in 'ours', 'edge') {
  $was = $env:LOCALAPPDATA; if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\flash-$what --no-first-run --no-default-browser-check http://127.0.0.1:8765/asks.html#$what" } else { $env:LOCALAPPDATA = "$env:TEMP\flash-$what"; mkdir $env:LOCALAPPDATA -Force | Out-Null; Start-Process .\hemo.exe "http://127.0.0.1:8765/asks.html#$what"; $env:LOCALAPPDATA = $was }
  Start-Sleep 5; $pad = Start-Process notepad -PassThru; Start-Sleep 2; [Hands]::Do(@('type', 'work')); $from = [Ear]::Now(); $front = [Hands]::Front(); Start-Sleep $(if ($what -eq 'alert') { 16 } else { 7 })
  "$what, $who`: $([Ear]::Since($from)); before in front: $front, now: $([Hands]::Front())"; [Hands]::Shot("$PWD\out\$what-$who.png"); Get-Process hemo, msedge, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
Stop-Process $server -Force; exit 0
