# Runs in the session over the network, as soon as that user is in: ours and Edge with remote.html.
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
function costs { $all = 0; foreach ($p in Get-Process hemo, msedge, dwm -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId) { if ($p.Name -ne 'dwm') { $all += $p.TotalProcessorTime.TotalMilliseconds } }; $all }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($who in 'ours', 'edge', 'ours again') { $url = "http://127.0.0.1:8765/remote.html?who=$($who -replace ' ', '%20')"; "--- $who"
  $a = Get-Date; if ($who -match 'ours') { $h = Start-Process C:\remote\hemo.exe $url -PassThru -RedirectStandardError "$o\errors.txt" } else { Start-Process $edge "--user-data-dir=$env:TEMP\remote --no-first-run --no-default-browser-check $url" }
  foreach ($i in 1..400) { if ([Hands]::Find($(if ($who -match 'ours') { 'Hemoglobin' } else { 'remote' }))) { break }; Start-Sleep -Milliseconds 25 }; "the window after $([int]((Get-Date) - $a).TotalMilliseconds) ms"
  $c = costs; $t = Get-Date; Start-Sleep 9; "ms of the processor a second meanwhile: $([int](((costs) - $c) / ((Get-Date) - $t).TotalSeconds))"; Start-Sleep 7; [Hands]::Shot("$o\$who.png")
  try { hands click 300 160 wait 200; hands click 200 175 wait 300 type 'hello there' wait 300 key ctrl+a wait 100 key ctrl+c wait 500; "copied: $(Get-Clipboard)"; Set-Clipboard 'from outside'; hands key ctrl+v wait 500; hands move 400 500 wait 200; $c = costs; $t = Get-Date; foreach ($i in 1..12) { hands wheel 0 -120 wait 90 }; hands wait 900; "the wheel, ms of the processor a second: $([int](((costs) - $c) / ((Get-Date) - $t).TotalSeconds))"; hands key f8 wait 500 } catch { "hands: $_" }
  [Hands]::Shot("$o\$who-after.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Where-Object SessionId -eq (Get-Process -Id $PID).SessionId | Stop-Process -Force; Start-Sleep 2 }
[R]::Beats(); Stop-Transcript | Out-Null; 'done' | Set-Content "$o\done.txt"
