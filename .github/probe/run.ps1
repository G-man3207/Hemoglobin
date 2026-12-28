# Runs in the session over the network: ours and Edge beside each other, and every 5 s what they cost, whoever is connected.
$o = 'C:\remote\out'; Start-Transcript "$o\run.txt" | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path C:\remote\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Diagnostics; using System.Runtime.InteropServices;
public static class R { [DllImport("user32")] public static extern int GetSystemMetrics(int i); [DllImport("dwmapi")] static extern int DwmFlush(); [DllImport("dwmapi")] static extern int DwmGetCompositionTimingInfo(IntPtr w, byte[] t); [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string name, int which, byte[] mode);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w);
  public static string Beats() { var w = Stopwatch.StartNew(); int n = 0, bad = 0; while (w.ElapsedMilliseconds < 1000) { if (DwmFlush() != 0) bad++; n++; } var t = new byte[292]; BitConverter.GetBytes(292).CopyTo(t, 0); int got = DwmGetCompositionTimingInfo(IntPtr.Zero, t); var m = new byte[220]; m[68] = 220; EnumDisplaySettingsW(null, -1, m); return string.Format("DwmFlush {0} a second ({1} failed), timing {2:X}: every {3:0.00} ms, the screen says {4} Hz, {5}x{6}, over the network: {7}", n, bad, got, BitConverter.ToInt64(t, 12) * 1000.0 / Stopwatch.Frequency, BitConverter.ToInt32(m, 184), GetSystemMetrics(0), GetSystemMetrics(1), GetSystemMetrics(0x1000)); }
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
}
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; Start-Sleep 12; [R]::Hide(); "$(Get-Date -Format HH:mm:ss) $env:USERNAME, session $((Get-Process -Id $PID).SessionId); $([R]::Beats())"
function old { $all = 0; foreach ($p in Get-Process hemo, msedge, dwm -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId) { if ($p.Name -ne 'dwm') { $all += $p.TotalProcessorTime.TotalMilliseconds } }; $all }
function costs($n) { $all = 0; foreach ($p in Get-Process $n -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId) { $all += $p.TotalProcessorTime.TotalMilliseconds }; $all }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
Start-Process $edge "--user-data-dir=$env:TEMP\again --no-first-run --no-default-browser-check --window-position=640,20 --window-size=600,700 http://127.0.0.1:8765/again.html?who=edge"; Start-Sleep 12
Start-Process C:\remote\hemo.exe 'http://127.0.0.1:8765/again.html?who=ours'; Start-Sleep 6; [Hands]::Shot("$o\before.png")
'ready' | Set-Content "$o\ready.txt"; $a = costs hemo; $e = costs msedge; $t = Get-Date
foreach ($i in 1..26) { Start-Sleep 5; $a2 = costs hemo; $e2 = costs msedge; $t2 = Get-Date; $s = ($t2 - $t).TotalSeconds; "$($t2.ToUniversalTime().ToString('HH:mm:ss')) ms a second: ours $([int](($a2 - $a) / $s)), Edge $([int](($e2 - $e) / $s)); $([R]::Beats())"; $a = $a2; $e = $e2; $t = $t2
  if ($i -eq 20) { [Hands]::Shot("$o\after.png"); try { [Hands]::Restore(); hands wait 500 move 300 400 wait 200; foreach ($k in 1..8) { hands wheel 0 -120 wait 90 }; hands wait 600; [Hands]::Shot("$o\scrolled.png") } catch { "hands: $_" } } }
Get-Process hemo, msedge -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId | Stop-Process -Force
[R]::Beats(); Stop-Transcript | Out-Null; 'done' | Set-Content "$o\done.txt"

