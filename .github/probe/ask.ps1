# As probe-prof, also for ONLY='http://127.0.0.1:8767/glow.html?f=none&rate=60&who=x' (../probe-tube), where nothing is scrolled.
$env:ONLY = 'http://127.0.0.1:8767/beats.html?mode=whole&w=0&t=90000&hz=60 stacks'
# Where the time goes while a film plays on the whole screen, function by function: hemo.exe in next/ (built with --symbols, hemo.pdb beside it) looked at 1,000 times a second by xperf, then the same for Chrome by library, or with OLD= for the build in old/. ONLY='h264.mp4 av1.mp4': these; with 'names' behind them the functions of Windows have theirs, too, which takes minutes. An address (https://...) in place of a film: that page on the whole screen while the wheel turns a notch each 100 ms, or only the page for 40 s if it is Speedometer. 'stacks' behind them: also who calls what takes time in Windows' own libraries (15 s of Speedometer then).
mkdir out, .github\probe\films -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class W {
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r);
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m);
  /// Turns the wheel down for so many seconds, over the middle of the screen, and back up after each half of it.
  public static void Turn(int seconds) { SetCursorPos(900, 600); for (int i = 0; i < seconds * 10; i++) { mouse_event(0x800, 0, 0, i / (seconds * 5) == 0 ? -120 : 120, IntPtr.Zero); System.Threading.Thread.Sleep(100); } }
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
}
public static class Glass {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] public struct Mode {
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate;
    [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsW(ref Mode m, int how);
  public static int Set(int w, int h) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(null, i, ref m); i++) if (m.width == w && m.height == h) return ChangeDisplaySettingsW(ref m, 0); return -9; }
}
"@
$films = '.github\probe\films'; $from = 'https://test-videos.co.uk/vids/bigbuckbunny'; $name = 'Big_Buck_Bunny_1080_10s_5MB'
foreach ($x in @('h264.mp4', "mp4/h264/1080/$name.mp4"), @('vp9.webm', "webm/vp9/1080/$name.webm"), @('av1.mp4', "mp4/av1/1080/$name.mp4")) { curl.exe -sfL -m 120 -o "$films\$($x[0])" "$from/$($x[1])" }
$log = "$PWD\out\seen.txt"; '' | Set-Content $log -Encoding ascii
$server = Start-Process python ".github\probe\films.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 3
$whos = if (Test-Path old) { 'old', 'ours' } else { 'ours', 'chrome' }
foreach ($x in @('ours', 'next'), @('old', 'old')) { if (Test-Path $x[1]) { mkdir "hemo-$($x[0])" -Force | Out-Null; $zip = Get-ChildItem $x[1] -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "hemo-$($x[0])" hemo.exe; Get-ChildItem $x[1] -Recurse -Filter *.pdb | ForEach-Object { "$($x[0]): $($_.Name) $($_.Length)"; Copy-Item $_.FullName "hemo-$($x[0])\" } } }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
"--- ours $(.\hemo-ours\hemo.exe --version), Chrome $((Get-Item $chrome).VersionInfo.ProductVersion), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS, the screen: $([Glass]::Set(1920, 1080))"; Start-Sleep 3
$xperf = 'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\xperf.exe'; $seconds = 10
$env:_NT_SYMCACHE_PATH = "$PWD\symcache"
foreach ($film in $(if ($env:ONLY) { $env:ONLY -split ' ' | Where-Object { $_ -match '4|webm|^http' } } else { 'h264.mp4', 'vp9.webm', 'av1.mp4' })) { foreach ($who in $whos) { $env:_NT_SYMBOL_PATH = "$PWD\hemo-$who$(if ($env:ONLY -match 'names') { ";srv*$PWD\sym*https://msdl.microsoft.com/download/symbols" })"
  $url = "http://127.0.0.1:8767/cost.html?f=$film&rate=$(if ($film -eq 'h264.mp4') { 60 } else { 30 })&who=$who$film"; $page = $film -match '^http'; if ($page) { $url = $film; $film = ($film -replace '^https?://|\W+$' -replace '\W+', '-') }; $dir = "$env:TEMP\prof-$(Get-Random)"; "=== $film, $who"
  if ($who -ne 'chrome') { $program = 'hemo.exe'; $kind = 'Hemoglobin'; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = $dir; mkdir $dir | Out-Null; Start-Process ".\hemo-$who\hemo.exe" $url; $env:LOCALAPPDATA = $was }
  else { $program = 'chrome.exe'; $kind = 'Chrome_WidgetWin_1'; Start-Process $chrome "--user-data-dir=$dir", '--no-first-run', '--no-default-browser-check', '--disable-search-engine-choice-screen', $url }
  $seconds = if ($url -match 'speedometer') { if ($env:ONLY -match 'stacks') { 15 } else { 40 } } else { 10 }; Start-Sleep 6; $w = [W]::Find($kind); foreach ($i in 1..5) { [W]::SetForegroundWindow($w) | Out-Null; Start-Sleep 1; try { hands key f11 wait 5000; break } catch { "not in front: $_" } }
  & $xperf -on PROC_THREAD+LOADER+PROFILE $(if ($env:ONLY -match 'stacks') { '-stackwalk', 'PROFILE' }) -BufferSize 1024 -MinBuffers 64 -MaxBuffers 320 -f "$env:TEMP\k.etl" 2>&1 | Out-Null; if ($page -and $url -notmatch 'speedometer|glow') { [W]::Turn($seconds) } else { Start-Sleep $seconds }
  & $xperf -d "$env:TEMP\$who.etl" 2>&1 | Out-Null
  [Hands]::Shot("$PWD\out\$who-$film.png")
  $roles = @{}; foreach ($x in Get-CimInstance Win32_Process -Filter "Name='$program' OR Name='dwm.exe'") { $roles["$($x.ProcessId)"] = if ($x.Name -ne $program) { 'dwm' } elseif ($x.CommandLine -match '--type=([a-z-]+)') { $Matches[1] } elseif ($x.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' } }
  Get-Process ($program -replace '\.exe') -ErrorAction SilentlyContinue | Stop-Process -Force
  $roles.GetEnumerator() | ForEach-Object { "$($_.Key) $($_.Value)" } | Set-Content "out\$who-$film.roles" -Encoding ascii
  & $xperf -i "$env:TEMP\$who.etl" -o "$env:TEMP\$who.csv" $(if ($who -ne 'chrome') { '-symbols' }) -a dumper 2>&1 | Select-Object -Last 3
  if ($env:ONLY -match 'stacks') { python .github\probe\who.py "$env:TEMP\$who.csv" "out\$who-$film.roles" $seconds "$who-$film" out }
  python .github\probe\prof.py "$env:TEMP\$who.csv" "out\$who-$film.roles" $seconds "$who-$film" out
  Remove-Item "$env:TEMP\$who.etl", "$env:TEMP\$who.csv" -ErrorAction SilentlyContinue
} }
Stop-Process $server -Force; Remove-Item $films -Recurse -Force; exit 0
