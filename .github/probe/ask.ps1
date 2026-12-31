# How evenly a website goes by on Windows under the wheel and under small steps as a touchpad gives them: 0.6.3 (old/), the build in next/ and Edge, on screens of several sizes. A strip of the screen is
$env:ONLY = 'https://www.hemoglobin.io/ 1920x1080@60,1920x1080@144'
# photographed as fast as that goes, of ours out of its window (some thousand times a second), of Edge off the screen, which waits for the compositor each time, so some of its pictures are missed; by its
# rows it says how far each new picture went. For ours it is counted for each beat of the screen what the compositor finds there then. And what each process took meanwhile, by its cycles.
# The animations of Windows are on, as at home: on a server they are off, and then nothing glides and websites hold still.
# $env:ONLY: the address, or "ADDRESS SIZES", as "https://a.example/ 1920x1080@100,2560x1440@100".
mkdir out, one, two -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Collections.Generic; using System.Linq; using System.Runtime.InteropServices; using System.Text; using System.Threading;
public static class Roll {
  [DllImport("user32")] static extern IntPtr GetDC(IntPtr w); [DllImport("gdi32")] static extern IntPtr CreateCompatibleDC(IntPtr d); [DllImport("gdi32")] static extern IntPtr SelectObject(IntPtr d, IntPtr o);
  [DllImport("gdi32")] static extern IntPtr CreateDIBSection(IntPtr d, int[] info, uint use, out IntPtr bits, IntPtr s, uint at); [DllImport("gdi32")] static extern bool BitBlt(IntPtr d, int x, int y, int w, int h, IntPtr s, int sx, int sy, uint how); [DllImport("gdi32")] static extern bool GdiFlush();
  [DllImport("user32")] static extern bool SetCursorPos(int x, int y); [DllImport("user32")] static extern void mouse_event(uint f, int x, int y, int d, IntPtr m); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms); [DllImport("dwmapi")] static extern int DwmFlush();
  const int WIDE = 64, MOST = 2400; public static int X, Y, H; static IntPtr screen, dc, bits; static int[] now = new int[WIDE * MOST];
  [DllImport("user32")] static extern int ReleaseDC(IntPtr w, IntPtr d); [DllImport("gdi32")] static extern bool DeleteDC(IntPtr d); [DllImport("gdi32")] static extern bool DeleteObject(IntPtr o);
  /// The window whose own picture is looked at, or none for the screen, and where the strip is in that.
  public static IntPtr Whose; static int x0, y0;
  static void Take() { BitBlt(dc, 0, 0, WIDE, H, screen, x0, y0, 0xCC0020); GdiFlush(); Marshal.Copy(bits, now, 0, WIDE * H); }
  [DllImport("dwmapi")] static extern int DwmGetCompositionTimingInfo(IntPtr w, byte[] about); [DllImport("user32")] static extern bool SystemParametersInfoW(uint what, uint a, IntPtr b, uint how);
  public static bool Animate() { return SystemParametersInfoW(0x1043, 0, (IntPtr)1, 3); }
  /// When the screen began with a picture, and how long each of them lasts, both in ticks of the clock.
  static long[] Row() { var b = new byte[296]; BitConverter.GetBytes(292).CopyTo(b, 0); DwmGetCompositionTimingInfo(IntPtr.Zero, b); return new[] { BitConverter.ToInt64(b, 28), BitConverter.ToInt64(b, 12) }; }
  static List<ulong[]> all; static List<double> when; static int shots; static double took; static long began;
  static void Watch(object ms) {
    timeBeginPeriod(1); screen = GetDC(Whose); dc = CreateCompatibleDC(screen); var map = CreateDIBSection(dc, new[] { 40, WIDE, -MOST, 1 | 32 << 16, 0, 0, 0, 0, 0, 0 }, 0, out bits, IntPtr.Zero, 0); var old = SelectObject(dc, map);
    var p0 = new int[2]; if (Whose != IntPtr.Zero) ClientToScreen(Whose, p0); x0 = X - p0[0]; y0 = Y - p0[1];
    began = System.Diagnostics.Stopwatch.GetTimestamp(); var w = System.Diagnostics.Stopwatch.StartNew(); ulong[] was = null; shots = 0; took = 0;
    while (w.ElapsedMilliseconds < (int)ms) {
      double a = w.Elapsed.TotalMilliseconds; Take(); shots++; var p = new ulong[H];
      for (int y = 0; y < H; y++) { ulong h = 14695981039346656037; int first = now[y * WIDE]; bool plain = true; for (int x = 0; x < WIDE; x += 2) { int c = now[y * WIDE + x]; plain &= c == first; h = (h ^ (uint)c) * 1099511628211; } p[y] = plain ? 0 : h; }
      bool same = was != null; for (int i = 0; same && i < H; i++) same = p[i] == was[i];
      if (!same) { all.Add(p); when.Add(a); was = p; } took += w.Elapsed.TotalMilliseconds - a;
      if (w.Elapsed.TotalMilliseconds - a < 0.7) Thread.SpinWait(4000);
    }
    SelectObject(dc, old); DeleteObject(map); DeleteDC(dc); ReleaseDC(Whose, screen);
  }
  /// How many rows further down the second one is than the first, by the rows that are there only once in both; int.MinValue if nobody can say.
  static int Shift(ulong[] a, ulong[] b) {
    var at = new Dictionary<ulong, int>(); for (int y = 0; y < H; y++) if (a[y] != 0) at[a[y]] = at.ContainsKey(a[y]) ? -1 : y;
    var votes = new Dictionary<int, int>(); var seen = new HashSet<ulong>(); int sum = 0, moved = 0;
    for (int y = 0; y < H; y++) { int from; if (b[y] == 0 || !seen.Add(b[y]) || !at.TryGetValue(b[y], out from) || from < 0) continue; int s = from - y, n; votes.TryGetValue(s, out n); votes[s] = n + 1; sum++; if (s != 0) moved++; }
    if (sum < 12) return int.MinValue;
    // What stays in its place, as a head of the page, has a vote for 0.
    var best = votes.Where(v => v.Key != 0).OrderByDescending(v => v.Value).FirstOrDefault(); return best.Value >= 8 && best.Value * 3 >= moved ? best.Key : moved * 5 < sum ? 0 : int.MinValue;
  }
  public static double Beat() { for (int i = 0; i < 3; i++) DwmFlush(); var w = System.Diagnostics.Stopwatch.StartNew(); for (int i = 0; i < 60; i++) DwmFlush(); return w.Elapsed.TotalMilliseconds / 60; }
  static double Of(List<double> l, double part) { if (l.Count == 0) return 0; var s = l.OrderBy(v => v).ToList(); return s[Math.Min(s.Count - 1, (int)(s.Count * part))]; }
  /// Turns the wheel `times` times by `each`, `pause` milliseconds apart, and says what somebody saw from the first step to the last. `wild`: the steps differ, as those of fingers do.
  public static string Go(int times, int each, int pause, bool wild, double beat, string file) {
    all = new List<ulong[]>(); when = new List<double>(); var t = new Thread(Watch) { Priority = ThreadPriority.Highest }; SetCursorPos(X + 200, Y + H / 2); Thread.Sleep(50); t.Start(times * pause + 900); Thread.Sleep(80); var r = new Random(7);
    var clock = System.Diagnostics.Stopwatch.StartNew(); for (int i = 0; i < times; i++) { mouse_event(0x800, 0, 0, wild ? each + r.Next(-Math.Abs(each) / 4, Math.Abs(each) / 4 + 1) : each, IntPtr.Zero); while (clock.ElapsedMilliseconds < (i + 1) * pause) Thread.Sleep(1); } double turned = clock.Elapsed.TotalMilliseconds + 80; t.Join();
    var steps = new List<int>(); var gaps = new List<double>(); var said = new StringBuilder(); double last = -1, first = -1; int lost = 0, back = 0, way = 0, sign = each < 0 ? 1 : -1;
    for (int k = 1; k < all.Count; k++) {
      int s = Shift(all[k - 1], all[k]); if (s == 0) continue; said.Append(when[k].ToString("0.0")).Append(' ').Append(s == int.MinValue ? "?" : s.ToString()).Append('\n');
      if (when[k] > turned) break;
      if (first < 0) { first = when[k]; last = first; continue; }
      gaps.Add(when[k] - last); last = when[k]; if (s == int.MinValue) lost++; else { steps.Add(s * sign); way += s * sign; if (s * sign < 0) back++; }
    }
    System.IO.File.WriteAllText(file, said.ToString());
    string by_beat = "";
    if (Whose != IntPtr.Zero && steps.Count > 5) {
      var row = Row(); double freq = System.Diagnostics.Stopwatch.Frequency / 1000.0, each_ = row[1] / freq, first_ = (row[0] - began) / freq; first_ -= Math.Floor(first_ / each_) * each_;
      var seen = new List<int>(); int k = 1; double begin = first + 30, end = turned; var stand = 0; var longest = 0; var n = 0; var none = 0; var changes = new List<double>(); int before = 0;
      for (double t0 = first_; t0 < end; t0 += each_) { int here = 0; while (k < all.Count && when[k] <= t0) { int s = Shift(all[k - 1], all[k]); if (s != int.MinValue) here += s * sign; k++; } if (t0 < begin) { before = here; continue; } n++; if (here == 0) { none++; stand++; longest = Math.Max(longest, stand); } else stand = 0; if (here > 0 && before > 0) changes.Add(200.0 * Math.Abs(here - before) / (here + before)); before = here; }
      by_beat = string.Format(" BEATS of {0:0.00} ms: {1} of {2} show nothing new, at most {3} in a row, two neighbours differ by {4:0} % (a tenth by {5:0});", each_, none, n, longest, Of(changes, 0.5), Of(changes, 0.9));
    }
    if (gaps.Count < 5) return "nothing moved (" + all.Count + " pictures in " + shots + " looks)";
    double time = last - first; int stands = gaps.Count(g => g > 1.6 * beat), missing = gaps.Sum(g => Math.Max(0, (int)Math.Round(g / beat) - 1));
    // How uneven the speed is from one picture to the next: the middle of how much two neighbours differ, against their mean.
    var uneven = new List<double>(); for (int k = 1; k < steps.Count; k++) if (steps[k] > 0 && steps[k - 1] > 0) uneven.Add(200.0 * Math.Abs(steps[k] - steps[k - 1]) / (steps[k] + steps[k - 1]));
    return by_beat.TrimStart() + string.Format(" {0:0.0} pictures a second (the screen {1:0.0}), {2} of {3} beats without a new one, {4} stands, the longest {5:0} ms; {6} px, a step {7:0} (from {8:0} to {9:0}), neighbours differ by {10:0} % (a tenth by {11:0}), {12} back, {13} unclear; {14} looks of {15:0.0} ms",
      gaps.Count * 1000 / time, 1000 / beat, missing, (int)Math.Round(time / beat), stands, gaps.Max(), way, Of(steps.Select(v => (double)v).ToList(), 0.5), Of(steps.Select(v => (double)v).ToList(), 0.1), Of(steps.Select(v => (double)v).ToList(), 0.9), Of(uneven, 0.5), Of(uneven, 0.9), back, lost, shots, took / Math.Max(1, shots));
  }
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint access, bool inherits, int id); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); [DllImport("kernel32")] static extern bool QueryProcessCycleTime(IntPtr p, out ulong c); [DllImport("kernel32")] static extern bool QueryThreadCycleTime(IntPtr t, out ulong c); [DllImport("kernel32")] static extern IntPtr GetCurrentThread();
  static double each; public static double Took(int id) {
    if (each == 0) { ulong a, b; var w = System.Diagnostics.Stopwatch.StartNew(); Thread.CurrentThread.Priority = ThreadPriority.Highest; QueryThreadCycleTime(GetCurrentThread(), out a); w.Restart(); while (w.ElapsedMilliseconds < 300) { } QueryThreadCycleTime(GetCurrentThread(), out b); each = (b - a) / w.Elapsed.TotalMilliseconds; Thread.CurrentThread.Priority = ThreadPriority.Normal; }
    var h = OpenProcess(0x1000, false, id); if (h == IntPtr.Zero) return 0; ulong c; var ok = QueryProcessCycleTime(h, out c); CloseHandle(h); return ok ? c / each : 0; }
  delegate bool Each(IntPtr w, IntPtr m); [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr m); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder t, int n); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n);
  [DllImport("user32")] public static extern bool SetForegroundWindow(IntPtr w); [DllImport("user32")] public static extern bool MoveWindow(IntPtr w, int x, int y, int a, int b, bool r); [DllImport("user32")] public static extern bool ShowWindow(IntPtr w, int how); [DllImport("user32")] static extern bool GetClientRect(IntPtr w, int[] r); [DllImport("user32")] static extern bool ClientToScreen(IntPtr w, int[] p);
  public static IntPtr Find(string kind) { IntPtr found = IntPtr.Zero; EnumWindows((w, m) => { var t = new StringBuilder(100); GetClassNameW(w, t, 100); if (IsWindowVisible(w) && t.ToString() == kind) { var n = new StringBuilder(300); GetWindowTextW(w, n, 300); if (n.Length > 0) { found = w; return false; } } return true; }, IntPtr.Zero); return found; }
  /// Puts the strip at a third of a window, below its bar.
  public static string At(IntPtr w, double part) { var r = new int[4]; var p = new int[2]; GetClientRect(w, r); ClientToScreen(w, p); X = p[0] + (int)(r[2] * part); Y = p[1] + 200; H = Math.Min(MOST, r[3] - 260); return r[2] + "x" + r[3] + " at " + p[0] + "," + p[1]; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Mode { [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; public short version, driver, size, extra; public int fields, x, y, turned, fixedOut; public short color, duplex, yres, tt, collate; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string form; public short logPixels; public int bits, width, height, flags, rate, a, b, c, d, e, f, g, h; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Device { public int size; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)] public string name; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string text; public int flags; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string id; [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 128)] public string key; }
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplayDevicesW(string device, int i, ref Device d, int flags); [DllImport("user32", CharSet = CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string device, int which, ref Mode m); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string device, ref Mode m, IntPtr w, int how, IntPtr p); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string device, IntPtr m, IntPtr w, int how, IntPtr p);
  public static string Devices() { var o = new List<string>(); var d = new Device { size = Marshal.SizeOf(typeof(Device)) }; for (int i = 0; EnumDisplayDevicesW(null, i, ref d, 0); i++) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; bool on = EnumDisplaySettingsW(d.name, -1, ref m); if ((d.flags & 1) != 0) o.Add(d.name + " " + d.text + " " + m.width + "x" + m.height + " " + m.rate + " Hz" + ((d.flags & 4) != 0 ? " first" : "")); } return string.Join("; ", o); }
  public static string Named(string part) { var d = new Device { size = Marshal.SizeOf(typeof(Device)) }; for (int i = 0; EnumDisplayDevicesW(null, i, ref d, 0); i++) if (d.text.Contains(part)) return d.name; return null; }
  public static string First() { var d = new Device { size = Marshal.SizeOf(typeof(Device)) }; for (int i = 0; EnumDisplayDevicesW(null, i, ref d, 0); i++) if ((d.flags & 4) != 0) return d.name; return null; }
  /// Gives a screen this size and rate; `first`: and makes it the first one, with 0 by 0 it goes off.
  public static string Put(string device, int x, int y, int w, int h, int rate, bool first) { var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; if (!EnumDisplaySettingsW(device, -1, ref m)) EnumDisplaySettingsW(device, 0, ref m); m.width = w; m.height = h; m.x = x; m.y = y; m.bits = 32; m.fields = 0x20 | 0x40000 | 0x80000 | 0x100000; if (rate > 0) { m.rate = rate; m.fields |= 0x400000; } int a = ChangeDisplaySettingsExW(device, ref m, IntPtr.Zero, 0x10000001 | (first ? 0x10 : 0), IntPtr.Zero), b = ChangeDisplaySettingsExW(null, IntPtr.Zero, IntPtr.Zero, 0, IntPtr.Zero); return a + "/" + b; }
  public static string Rates(string device) { var o = new SortedSet<string>(); var m = new Mode { size = (short)Marshal.SizeOf(typeof(Mode)) }; for (int i = 0; EnumDisplaySettingsW(device, i, ref m); i++) if (m.width >= 1280) o.Add(m.width.ToString("0000") + "x" + m.height + "@" + m.rate); return string.Join(" ", o); }
}
'@
# Windows 11 asks on its first start what it may tell Microsoft, in a window over all others.
$asks = @(Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue); if ($asks) { $asks | Stop-Process -Force; Start-Sleep 4; [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep 1; "the window of the first start and the Start menu after it are gone" }
[Hands]::Sharp(); "animations on: $([Roll]::Animate())"
$url, $sizes = "$(if ($env:ONLY) { $env:ONLY } else { 'https://www.hemoglobin.io/' })" -split ' '; if (-not $sizes) { $sizes = '1024x768', '1920x1080' } else { $sizes = $sizes -split ',' }
foreach ($x in @('one', 'old'), @('two', 'next')) { $zip = Get-ChildItem $x[1] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[0] hemo.exe; "$($x[0]) ($($x[1])/): $(& ".\$($x[0])\hemo.exe" --version)" } }
"$((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS, $((Get-CimInstance Win32_OperatingSystem).Caption); screens: $([Roll]::Devices())"; "sizes: $([Roll]::Rates([Roll]::First()))"
function costs { $all = @{}; foreach ($x in Get-CimInstance Win32_Process -Filter "Name='hemo.exe' OR Name='dwm.exe' OR Name='msedge.exe'") { $role = if ($x.Name -eq 'msedge.exe') { 'edge' } elseif ($x.Name -ne 'hemo.exe') { 'dwm' } elseif ($x.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; $all[$role] += [Roll]::Took($x.ProcessId) }; $all }
function gone { Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
function round($who, $w, $wide, $high, $name) {
  [Roll]::Whose = [IntPtr]::Zero <# ours off the screen as well: since 0.8.1 a chain shows it, and GDI has it a tenth of a second later #>; $null = [Roll]::SetForegroundWindow($w); Start-Sleep 1; $beat = [Roll]::Beat(); "$who, $name`: the page $([Roll]::At($w, 0.36))"; [Hands]::Shot("$PWD\out\$who-$name.png")
  foreach ($way in @('the wheel, a notch each 120 ms', 30, -120, 120, $false), @('the wheel, fast', 60, -120, 40, $false), @('two fingers, each 8 ms', 400, -24, 8, $true)) {
    [Hands]::Do(@('key', 'ctrl+home', 'wait', '1500')); $a = costs; $t = Get-Date; $said = [Roll]::Go($way[1], $way[2], $way[3], $way[4], $beat, "$PWD\out\$who-$name-$($way[0] -replace '\W', '').txt"); $b = costs; $s = ((Get-Date) - $t).TotalSeconds
    "    $($way[0]): $said"; "        ms of the processor a second: $(($b.Keys | Sort-Object { $a[$_] - $b[$_] } | ForEach-Object { "$_ $([int](($b[$_] - $a[$_]) / $s))" }) -join ', ')"; Start-Sleep 1 }
}
# A size as 1280x720@144 is for a screen that only pretends, as GitHub's own knows 64 pictures a second and no others: https://github.com/VirtualDrivers/Virtual-Display-Driver. It is the only one then.
function pretended {
  $cpu = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'ARM64' } else { 'x64' }; Invoke-WebRequest "https://github.com/VirtualDrivers/Virtual-Display-Driver/releases/download/25.5.2/Signed-Driver-v24.12.24-$cpu.zip" -OutFile vdd.zip -UseBasicParsing; Expand-Archive vdd.zip vdd -Force; Invoke-WebRequest https://github.com/nefarius/nefcon/releases/download/v1.21.1/nefcon_v1.21.1.zip -OutFile nefcon.zip -UseBasicParsing; Expand-Archive nefcon.zip nefcon -Force
  $inf = (Get-ChildItem vdd -Recurse -Filter MttVDD.inf | Select-Object -First 1).FullName; $tool = (Get-ChildItem nefcon -Recurse -Filter nefconc.exe | Where-Object FullName -Match $cpu | Select-Object -First 1).FullName
  mkdir C:\VirtualDisplayDriver -Force | Out-Null; $xml = Get-Content (Get-ChildItem vdd -Recurse -Filter vdd_settings.xml | Select-Object -First 1).FullName -Raw; $xml = $xml -replace '<resolution>\s*<width>1366</width>\s*<height>768</height>', '<resolution><width>1280</width><height>720</height>'; Set-Content C:\VirtualDisplayDriver\vdd_settings.xml $xml -Encoding utf8
  $signer = (Get-AuthenticodeSignature (Get-ChildItem vdd -Recurse -Filter *.cat | Select-Object -First 1).FullName).SignerCertificate; $s = New-Object System.Security.Cryptography.X509Certificates.X509Store 'TrustedPublisher', 'LocalMachine'; $s.Open('ReadWrite'); $s.Add($signer); $s.Close()
  "  by $($signer.Subject -replace ',.*'): $(& $tool --create-device-node --hardware-id 'Root\MttVDD' --class-name Display --class-guid '4D36E968-E325-11CE-BFC1-08002BE10318' 2>&1) $(& $tool --install-driver --inf-path $inf 2>&1)"; Start-Sleep 8
  $first = [Roll]::First(); $two = [Roll]::Named('Virtual'); if (-not $two) { "  no such screen: $([Roll]::Devices())"; return $false }; "  it can: $([Roll]::Rates($two))"; "  beside it: $([Roll]::Put($two, 2000, 0, 1280, 720, 60, $false))"; Start-Sleep 3; "  alone: $([Roll]::Put($first, 0, 0, 0, 0, 0, $false)), $([Roll]::Devices())"; Start-Sleep 3
}
# Another size and rate for the only screen. Windows 2025 (and so 11) lets nobody choose one of a screen that pretends: there it comes anew each time, and can do nothing but that one.
function suit($wide, $high, $rate) {
  $said = [Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false); if (-not $rate -or [Roll]::Devices() -match "${wide}x$high $rate Hz first") { return $said }
  $file = 'C:\VirtualDisplayDriver\vdd_settings.xml'; $xml = (Get-Content $file -Raw) -replace '(?s)<g_refresh_rate>.*</g_refresh_rate>', "<g_refresh_rate>$rate</g_refresh_rate>" -replace '(?s)<resolutions>.*</resolutions>', "<resolutions><resolution><width>$wide</width><height>$high</height><refresh_rate>$rate</refresh_rate></resolution></resolutions>"; Set-Content $file $xml -Encoding utf8
  $there = Get-PnpDevice -Class Display | Where-Object { $_.HardwareID -contains 'Root\MttVDD' }; $null = pnputil /restart-device $there.InstanceId; Start-Sleep 7
  if ([Roll]::Devices() -match '(\\\\\.\\DISPLAY\d+) Microsoft Hyper-V') { $null = [Roll]::Put($Matches[1], 0, 0, 0, 0, 0, $false); Start-Sleep 3 }; "$said, so it came anew"
}
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
  "=== $size`: $(suit $wide $high $rate), now $([Roll]::Devices())"; Start-Sleep 3
  foreach ($x in 'one', 'two', 'Edge') {
    if ($x -eq 'Edge') { Start-Process 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe' "--user-data-dir=$env:TEMP\roll-edge", '--no-first-run', '--no-default-browser-check', '--start-maximized', $url; $kind = 'Chrome_WidgetWin_1' }
    else { if (-not (Test-Path ".\$x\hemo.exe")) { continue }; $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\roll-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; Start-Process ".\$x\hemo.exe" $url; $env:LOCALAPPDATA = $was; $kind = 'Hemoglobin' }
    Start-Sleep 10; $w = [Roll]::Find($kind); $large = 3; $null = [Roll]::ShowWindow($w, $large); Start-Sleep 3; round $x $w $wide $high ($size -replace '@', '-'); gone
  }
}
exit 0
