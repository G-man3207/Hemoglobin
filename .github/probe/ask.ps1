# The window of the browser is in some state (put away, covered, on the whole screen, with a sheet or a question open, only a private one is there), and somebody clicks a link in another program: is its page there, in front, and does it move?
$env:ONLY = 'ours'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
[ComImport, Guid("a5cd92ff-29be-454c-8d04-d82879fb3f1b"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDesks { [PreserveSig] int IsHere(IntPtr w, out int here); [PreserveSig] int Which(IntPtr w, out Guid id); [PreserveSig] int Move(IntPtr w, ref Guid id); }
public static class D {
  delegate bool Each(IntPtr w, IntPtr a); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr a); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32")] static extern bool IsIconic(IntPtr w);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder s, int n); [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr w, out uint p); [DllImport("user32")] static extern IntPtr GetForegroundWindow();
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("dwmapi")] static extern int DwmGetWindowAttribute(IntPtr w, int a, out int v, int n);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  static IDesks desks = (IDesks)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("aa509086-5ca9-4c25-8f95-589d3c07b48a"))); static List<Guid> known = new List<Guid>();
  // All windows of these programs: on which desktop, whether that is the one that shows, and which is in front.
  public static string All(string programs) { var s = ""; var names = new HashSet<string>(programs.Split(' ')); EnumWindows((w, a) => { uint p; GetWindowThreadProcessId(w, out p); string n; try { n = System.Diagnostics.Process.GetProcessById((int)p).ProcessName.ToLower(); } catch { return true; }
      if (!IsWindowVisible(w) || !names.Contains(n)) return true; var t = new StringBuilder(200); GetWindowTextW(w, t, 200); if (t.Length == 0) return true; int here; Guid id; int bad = desks.IsHere(w, out here), worse = desks.Which(w, out id); int cloaked; DwmGetWindowAttribute(w, 14, out cloaked, 4);
      if (worse == 0 && id != Guid.Empty && !known.Contains(id)) known.Add(id);
      s += "\n      " + n + " '" + t + "': desktop " + (worse == 0 ? (known.IndexOf(id) + 1).ToString() : "? " + worse.ToString("x")) + (bad == 0 ? here != 0 ? ", the one that shows" : ", not the one that shows" : ", bad " + bad.ToString("x")) + (cloaked != 0 ? ", cloaked " + cloaked : "") + (IsIconic(w) ? ", put away" : "") + (GetForegroundWindow() == w ? ", IN FRONT" : ""); return true; }, IntPtr.Zero); return s; } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [D]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$others = @{ edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; chrome = "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" }; $here = "$PWD"
function start-one($who, $n, $more) { $url = "http://127.0.0.1:8765/desks.html?who=$who&n=$n"; if ($others[$who]) { Start-Process $others[$who] "--user-data-dir=$env:TEMP\states-$who --no-first-run --no-default-browser-check --hide-crash-restore-bubble $more $(if ($n) { $url })" } else { Start-Process .\hemo.exe $(if ($n) { $url } else { '--window' }) -WindowStyle Normal } }
# As the shell opens a link for a program that the user is in: by the box of Win+R, which has the keyboard then.
function link($who, $n) { $url = "http://127.0.0.1:8765/desks.html?who=$who&n=$n"; $line = if ($others[$who]) { "`"$($others[$who])`" --user-data-dir=$env:TEMP\states-$who `"$url`"" } else { "`"$here\hemo.exe`" `"$url`"" }
    [System.Windows.Forms.Clipboard]::SetText($line); hands key win+r wait 1500 key ctrl+a key ctrl+v wait 500 key enter wait 6000 }
function say($what) { "   $what$([D]::All('hemo msedge chrome notepad'))" }
function begin($who) { Get-Process hemo, msedge, chrome, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; Remove-Item "$env:TEMP\states-$who", "$env:LOCALAPPDATA\hemo*", "$env:LOCALAPPDATA\Hemoglobin*" -Recurse -Force -ErrorAction SilentlyContinue; [D]::Hide(); start-one $who 1; Start-Sleep 7; [D]::Hide() }
$n = 10
foreach ($who in $(if ($env:ONLY) { -split $env:ONLY } else { 'ours', 'edge' })) {
    if ($who -eq 'ours' -and !$zip) { continue }
    "=== $who"
    foreach ($state in 'put away', 'covered by another window', 'whole screen (F11)', 'half of the screen (Win+Left)', 'the print sheet is open', 'Find is open', 'a page asks (alert)', 'the menu is open', 'the address is being typed', 'only a private window', 'the last window was closed', 'put away while on the whole screen', 'the start menu was open') {
        $n++; begin $who; $pad = $null
        switch -Regex ($state) {
            '^put away$' { hands key win+down wait 700 key win+down wait 1200 }
            '^covered' { $pad = Start-Process notepad -PassThru; Start-Sleep 3; hands key win+up wait 1500 }
            '^whole' { hands key f11 wait 2000; $pad = Start-Process notepad -PassThru; Start-Sleep 3 }
            '^half' { hands key win+left wait 1500 key escape wait 700; $pad = Start-Process notepad -PassThru; Start-Sleep 3 }
            'print' { hands key ctrl+p wait 4000 }
            'Find' { hands key ctrl+f wait 800 type page wait 800 }
            'alert' { hands key ctrl+l wait 500; [System.Windows.Forms.Clipboard]::SetText('data:text/html,<title>asks</title><button autofocus onclick="alert(1)">ask'); hands key ctrl+v wait 300 key enter wait 2000 key enter wait 1500 }
            'menu is open' { if ($who -eq 'edge') { hands key alt+f wait 1500 } else { hands key f10 wait 1500 } }
            'address' { hands key ctrl+l wait 500 type abc wait 1000 }
            'private' { hands key ctrl+shift+n wait 4000; $p1 = [D]::All('hemo msedge'); hands wait 200; Start-Process $(if ($others[$who]) { $others[$who] } else { '.\hemo.exe' }) $(if ($others[$who]) { "--user-data-dir=$env:TEMP\states-$who --inprivate" } else { '--private' }) -ErrorAction SilentlyContinue; Start-Sleep 2; hands key alt+tab wait 1500 key ctrl+w wait 1500 }
            'last window' { hands key alt+f4 wait 2500 }
            'away while' { hands key f11 wait 1500 key win+m wait 1500 }
            'start menu' { hands key win wait 1500 }
        }
        say "$state, before"; [D]::Hide(); link $who $n; say "$state, after the link $n"; [Hands]::Shot("$PWD\out\$who-$n.png")
        $lines = Get-Content $log | Where-Object { $_ -match "$who page $n`:" }; "      page $n says: $(($lines | ForEach-Object { ($_ -split ': ', 2)[1] }) -join ' | ')"
    }
}
Get-Process hemo, msedge, chrome, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
