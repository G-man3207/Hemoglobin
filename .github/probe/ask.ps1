# The computer goes to another time zone while ours and Edge are open: what do their pages say, before and after somebody clicks on the window? And whether the ICU of Windows tells a program that runs already.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class Z { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern IntPtr LoadLibraryExW(string n, IntPtr z, uint f); [DllImport("kernel32", CharSet = CharSet.Ansi)] static extern IntPtr GetProcAddress(IntPtr l, string n);
  delegate int Zone(byte[] into, int room, ref int bad); delegate void Version(byte[] v);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  public static string Ask() { var s = ""; foreach (var l in new[] { "icuin.dll", "icu.dll" }) { var h = LoadLibraryExW(l, IntPtr.Zero, 0x800); s += l + (h == IntPtr.Zero ? " isn't there; " : ": "); if (h == IntPtr.Zero) continue; var v = GetProcAddress(h, "u_getVersion"); if (v != IntPtr.Zero) { var b = new byte[4]; ((Version)Marshal.GetDelegateForFunctionPointer(v, typeof(Version)))(b); s += "version " + b[0] + "." + b[1] + ", "; }
      foreach (var n in new[] { "ucal_getDefaultTimeZone", "ucal_getHostTimeZone" }) { var f = GetProcAddress(h, n); if (f == IntPtr.Zero) { s += n + " isn't in it, "; continue; } var into = new byte[260]; int bad = 0; int len = ((Zone)Marshal.GetDelegateForFunctionPointer(f, typeof(Zone)))(into, 128, ref bad); s += n + " " + Encoding.Unicode.GetString(into, 0, 2 * Math.Max(len, 0)) + " (" + bad + "), "; } } return s; } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [Z]::Hide()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe }
$was = tzutil /g; tzutil /s 'W. Europe Standard Time'; "at home, $(tzutil /g): $([Z]::Ask())"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; Start-Process $edge "--user-data-dir=$env:TEMP\travel --no-first-run --no-default-browser-check http://127.0.0.1:8765/travel.html?who=edge"; Start-Sleep 6; Start-Process .\hemo.exe 'http://127.0.0.1:8765/travel.html?who=ours'; Start-Sleep 5; [Z]::Hide()
foreach ($to in 'Tokyo Standard Time', 'Eastern Standard Time') { "$((Get-Date).ToUniversalTime().ToString('HH:mm:ss')) to $to"; tzutil /s $to; Start-Sleep 4; "  $([Z]::Ask())"; "$((Get-Date).ToUniversalTime().ToString('HH:mm:ss')) a click on another window and back on ours"; $p = Start-Process notepad -PassThru; Start-Sleep 3; $p | Stop-Process -Force; Get-Process notepad -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; [Hands]::Restore(); hands click 400 400 wait 3000 }
Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; tzutil /s $was; Get-Content $log | Where-Object { $_ -match '^### \d' }; Stop-Process $server -Force; exit 0
