# What games hear of the mouse at 100, 125 and 150 %, ours beside Edge: movementX and movementY while the pointer is locked, and without.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class L { [DllImport("user32", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, int a, int[] b, uint how); [DllImport("user32")] static extern bool GetCursorPos(int[] at);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  public static string Speed() { var a = new int[3]; SystemParametersInfoW(3, 0, a, 0); var b = new int[1]; SystemParametersInfoW(0x70, 0, b, 0); return "accelerated " + string.Join(",", a) + ", speed " + b[0]; }
  public static void Set(int precise, int speed) { SystemParametersInfoW(4, 0, new[] { precise == 1 ? 6 : 0, precise == 1 ? 10 : 0, precise }, 0); SystemParametersInfoW(0x71, 0, null, 0); }
  public static string At() { var a = new int[2]; GetCursorPos(a); return a[0] + "," + a[1]; } }
"@
[L]::Hide(); "the pointer: $([L]::Speed())"
# What Windows itself makes of the same steps with a pointer that nobody holds.
foreach ($k in 0, 1, 2) { [Hands]::Scale($k); Start-Sleep 2; hands move 300 400 wait 100; $a = [L]::At(); hands by 30 10 wait 60; $b = [L]::At(); hands by -5 7 wait 60; $c = [L]::At(); foreach ($i in 1..9) { hands by 1 0 wait 40 }; "  Windows, step $k`: $a, by 30,10 $b, by -5,7 $c, by 9 times 1,0 $([L]::At())" }
foreach ($k in 0, 1, 2) { [Hands]::Scale($k); Start-Sleep 3
  foreach ($who in 'ours', 'edge', 'ours&raw', 'edge&raw') { $url = "http://127.0.0.1:8765/steps.html?who=$who"
    if ($who -match 'ours') { Start-Process .\hemo.exe "`"$url`"" } else { Start-Process $edge "--user-data-dir=$env:TEMP\steps --no-first-run --no-default-browser-check `"$url`"" }; Start-Sleep 6; [L]::Hide(); hands wait 300
    hands click 300 400 wait 1500 by 30 10 wait 60 by -5 7 wait 60; foreach ($i in 1..9) { hands by 1 0 wait 40 }; hands wait 300 type s wait 500; foreach ($i in 1..30) { hands by 60 0 wait 5 }; hands wait 200 type s wait 400 key escape wait 700
    if ($who -notmatch 'raw') { "  $who, step ${k}: the pointer is at $([L]::At()) after"; hands type s wait 300 move 300 400 wait 100 move 301 400 wait 60 move 302 400 wait 60 move 303 400 wait 60 move 310 400 wait 300 type f wait 700 }
    [Hands]::Shot("$PWD\out\$($who -replace '\W')-$k.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
Get-Content $log | Where-Object { $_ -match '^### (ours|edge)' }
Stop-Process $server -Force; exit 0
