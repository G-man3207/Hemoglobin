# Speedometer 3.1 IN A WINDOW of 1920x1080, where pages are painted (probe-pair does it without one): the build of old/ and that of next/ in turns, and Edge once. The benchmark comes from its own repository and is served from here, with one script more that says the score.
$env:ONLY = 'rounds=4 iterations=5'
# ONLY='rounds=4 iterations=5'
mkdir out -Force | Out-Null
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W { delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool SetForegroundWindow(IntPtr w);
  public static void Largest(string kind) { EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); var k = t.ToString(); if (IsWindowVisible(w)) { if (k == "CASCADIA_HOSTING_WINDOW_CLASS" || k == "ConsoleWindowClass") ShowWindow(w, 6); if (k == kind) { ShowWindow(w, 3); SetForegroundWindow(w); } } return true; }, IntPtr.Zero); } }
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
"@
$rounds = if ($env:ONLY -match 'rounds=(\d+)') { [int]$Matches[1] } else { 4 }; $times = if ($env:ONLY -match 'iterations=(\d+)') { [int]$Matches[1] } else { 5 }
git clone -q --depth 1 -b release/3.1 https://github.com/WebKit/Speedometer .github\probe\speedo 2>&1 | Out-Null
$f = '.github\probe\speedo\index.html'; $s = Get-Content $f -Raw
$more = '<script>addEventListener("load", () => { const t = setInterval(() => { if (!globalThis.benchmarkClient?._hasResults) return; clearInterval(t); fetch("/score-" + new URLSearchParams(location.search).get("who") + "-" + benchmarkClient.metrics.Score.mean.toFixed(2), { method: "POST" }) }, 1000) })</script></head>'
$s.Replace('</head>', $more) | Set-Content $f -Encoding utf8
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\speed.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name), the screen: $([Glass]::Set(1920, 1080))"
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "is-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "is-$x" hemo.exe; "$x is $(& ".\is-$x\hemo.exe" --version)" } }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $all = @{ old = @(); next = @(); edge = @() }; $k = 0; Get-ChildItem .github\probe\speedo | Select-Object -First 3 | ForEach-Object { "  $($_.Name)" }
$turns = @(); foreach ($r in 1..$rounds) { $turns += if ($r % 2) { 'old', 'next' } else { 'next', 'old' } }; $turns += 'edge'
foreach ($who in $turns) { $k++; $name = "$who$k"; $url = "http://127.0.0.1:8765/speedo/index.html?startAutomatically=true&iterationCount=$times&who=$name"
  if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\score --no-first-run --no-default-browser-check $url"; $kind = 'Chrome_WidgetWin_1' } elseif (Test-Path "is-$who") { $kind = 'Hemoglobin'; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\score-$k"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\is-$who\hemo.exe" $url; $env:LOCALAPPDATA = $was } else { continue }
  Start-Sleep 2; [W]::Largest($kind); $n = 0; foreach ($i in 1..100) { Start-Sleep 1; if ((Get-Content $log -Raw) -match "score-$name-([0-9.]+)") { $n = [double]$Matches[1]; break } }
  $all[$who] += $n; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; "  $name $n" }
foreach ($x in 'old', 'next', 'edge') { if ($all[$x]) { $l = $all[$x] | Sort-Object; "Speedometer in a window, $x`: median $($l[[int][Math]::Floor(($l.Count - 1) / 2)]), mean $([Math]::Round(($l | Measure-Object -Average).Average, 2)) ($($all[$x] -join ' '))" } }
Stop-Process $server -Force; exit 0
