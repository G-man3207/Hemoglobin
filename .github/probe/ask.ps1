# Virtual desktops: somebody has the browser on the first one and clicks a link in another program on the second one. Where does the page open? And where are the windows after a restart?
$env:ONLY = 'ours chrome'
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
function start-one($who, $n, $more) { $url = "http://127.0.0.1:8765/desks.html?who=$who&n=$n"; if ($others[$who]) { Start-Process $others[$who] "--user-data-dir=$env:TEMP\desks-$who --no-first-run --no-default-browser-check --hide-crash-restore-bubble $more $(if ($n) { $url })" } else { Start-Process .\hemo.exe $(if ($n) { $url } else { '--window' }) -WindowStyle Normal } }
# As the shell opens a link for a program that the user is in: by the box of Win+R, which has the keyboard then.
function link($who, $n) { $url = "http://127.0.0.1:8765/desks.html?who=$who&n=$n"; $line = if ($others[$who]) { "`"$($others[$who])`" --user-data-dir=$env:TEMP\desks-$who `"$url`"" } else { "`"$here\hemo.exe`" `"$url`"" }
    [System.Windows.Forms.Clipboard]::SetText($line); hands key win+r wait 1500 key ctrl+a key ctrl+v wait 500 key enter wait 6000 }
function say($what) { "   $what$([D]::All('hemo msedge chrome notepad'))" }
foreach ($who in $(if ($env:ONLY) { -split $env:ONLY } else { 'chrome', 'ours', 'edge' })) {
    if ($who -eq 'ours' -and !$zip) { continue }
    "=== $who"; [D]::Hide(); start-one $who 1; Start-Sleep 8; say 'one window, one desktop'
    hands key win+ctrl+d wait 2500; Start-Process notepad; Start-Sleep 4; say 'a second desktop with a notepad'
    link $who 2; say 'a link of another program there'; [Hands]::Shot("$PWD\out\$who-2.png")
    hands key win+ctrl+right wait 3000; say 'away by keys'; hands key win+ctrl+left wait 4000; say 'and back by keys, nobody clicks'; [Hands]::Shot("$PWD\out\$who-back.png")
    hands key win+ctrl+left wait 2500; say 'back on the first desktop'
    link $who 3; say 'a link of another program there'; [Hands]::Shot("$PWD\out\$who-3.png")
    hands key win+ctrl+right wait 2500; say 'on the second desktop'
    link $who 4; say 'a link of another program there'
    "   the browser ends and starts again on the second desktop"; Get-Process $(@{ edge = 'msedge'; chrome = 'chrome'; ours = 'hemo' }[$who]) -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; [D]::Hide(); hands click 5 5 key win+ctrl+right wait 2500; say 'without it'; if ($who -eq 'ours') { $own = "$env:LOCALAPPDATA\Hemoglobin\Profiles\default"; if (Test-Path $own) { [IO.File]::WriteAllText("$own\reopens", "on`n") } else { "no folder $own" } }; start-one $who $null '--restore-last-session'; Start-Sleep 9; say 'after that'; [Hands]::Shot("$PWD\out\$who-4.png")
    Get-Process hemo, msedge, chrome, notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; [D]::Hide(); hands click 5 5 key win+ctrl+f4 wait 2500
}
Get-Content $log | Where-Object { $_ -match '^### \d' }; Stop-Process $server -Force; exit 0
