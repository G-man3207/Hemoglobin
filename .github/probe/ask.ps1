# Does a tone have holes while something else uses all of the processor? What Windows plays is recorded, in ours and in Edge.
$env:ONLY = 'stops 90 300'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -ReferencedAssemblies System.Core @"
using System; using System.Collections.Generic; using System.Linq; using System.Runtime.InteropServices; using System.Threading;
[ComImport, Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")] class All { }
[ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IAll { void a(); [PreserveSig] int Usual(int flow, int role, out IOne d); }
[ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IOne { [PreserveSig] int Activate(ref Guid id, int where, IntPtr p, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[ComImport, Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IClient { [PreserveSig] int Begin(int mode, uint flags, long room, long period, IntPtr format, IntPtr session); [PreserveSig] int Size(out uint n); void c(); void d(); void e(); [PreserveSig] int Format(out IntPtr f); void g(); [PreserveSig] int Start(); [PreserveSig] int Stop(); void j(); void k(); [PreserveSig] int Service(ref Guid id, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[ComImport, Guid("C8ADBD64-E71E-48a0-A4DE-185C395CD317"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface ITakes { [PreserveSig] int Get(out IntPtr data, out uint frames, out uint flags, out ulong at, out ulong when); [PreserveSig] int Done(uint n); [PreserveSig] int Next(out uint n); }
public static class Ear {
  [DllImport("avrt", CharSet = CharSet.Unicode)] static extern IntPtr AvSetMmThreadCharacteristicsW(string task, ref uint i); [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32")] static extern bool ShowWindow(IntPtr w, int how);
  public static void Hide() { foreach (var k in new[] { "CASCADIA_HOSTING_WINDOW_CLASS", "ConsoleWindowClass" }) { var t = FindWindowW(k, null); if (t != IntPtr.Zero) ShowWindow(t, 6); } }
  // Hears so many seconds, and says how many blocks of 2 ms were silent, in how many holes, and whether the wave jumps.
  public static string Hear(double seconds) { string said = ""; var t = new Thread(() => { try { said = Record(seconds); } catch (Exception e) { said = e.Message; } }); t.SetApartmentState(ApartmentState.MTA); t.Priority = ThreadPriority.Highest; t.Start(); t.Join(); return said; }
  static string Record(double seconds) { uint i = 0; AvSetMmThreadCharacteristicsW("Pro Audio", ref i); IOne d; int bad = ((IAll)new All()).Usual(0, 0, out d); if (bad != 0) return "no sound card " + bad.ToString("x"); object o; var id = typeof(IClient).GUID; d.Activate(ref id, 23, IntPtr.Zero, out o); var c = (IClient)o; IntPtr f; c.Format(out f); int channels = Marshal.ReadInt16(f, 2), rate = Marshal.ReadInt32(f, 4), bits = Marshal.ReadInt16(f, 14);
    bad = c.Begin(0, 0x20000, 20000000, 0, f, IntPtr.Zero); if (bad != 0) return "can't hear " + bad.ToString("x"); id = typeof(ITakes).GUID; c.Service(ref id, out o); var takes = (ITakes)o; c.Start(); var all = new List<float>(); var watch = System.Diagnostics.Stopwatch.StartNew(); int lost = 0;
    while (watch.Elapsed.TotalSeconds < seconds) { uint n; takes.Next(out n); if (n == 0) { Thread.Sleep(3); continue; } IntPtr data; uint frames, flags; ulong at, when; takes.Get(out data, out frames, out flags, out at, out when); if ((flags & 1) != 0) lost++; if ((flags & 2) != 0) { for (int k = 0; k < frames; k++) all.Add(0); } else { var x = new float[frames * channels]; Marshal.Copy(data, x, 0, x.Length); for (int k = 0; k < frames; k++) all.Add(x[k * channels]); } takes.Done(frames); }
    c.Stop(); int b = rate / 500; var loud = new List<double>(); for (int k = 0; k + b <= all.Count; k += b) { double s = 0; for (int j = 0; j < b; j++) s += all[k + j] * all[k + j]; loud.Add(Math.Sqrt(s / b)); } if (loud.Count == 0) return "nothing came"; var usual = loud.OrderBy(v => v).ElementAt(loud.Count * 3 / 4); if (usual < 0.001) return "silence, " + loud.Count + " blocks";
    int silent = 0, holes = 0, longest = 0, run = 0; foreach (var v in loud) { if (v < usual * 0.3) { silent++; run++; if (run == 1) holes++; longest = Math.Max(longest, run); } else run = 0; }
    // A tone of 440 Hz never goes further than that from one sample to the next.
    double most = 0; int jumps = 0, last = -1000; double limit = usual * 1.42 * 2 * Math.PI * 440 / rate * 2.5; for (int k = 1; k < all.Count; k++) { double x = Math.Abs(all[k] - all[k - 1]); most = Math.Max(most, x); if (x > limit) { if (k - last > rate / 100) jumps++; last = k; } }
    return string.Format("{0} holes, {1} ms silent in {2:0.0} s, the longest {3} ms; {4} jumps in the wave, {5} breaks of the recorder ({6} Hz, loud {7:0.000})", holes, silent * 2, all.Count / (double)rate, longest * 2, jumps, lost, rate, usual); }
}
"@
Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\spin.exe" @"
using System.Threading; public static class P { static double x; public static void Main(string[] a) { for (int i = 0; i < int.Parse(a[0]); i++) new Thread(() => { double y = 1; while (true) { for (int k = 0; k < 1000000; k++) y = y * 1.0000001 + 0.5; x = y; } }).Start(); } }
"@
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; [Ear]::Hide(); $cores = [Environment]::ProcessorCount
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
# ONLY=prio: which of our threads have to come first for that? Their priorities are set from outside, step by step.
if ($env:ONLY -eq 'prio') {
    Add-Type 'using System; using System.Runtime.InteropServices; public static class R { [DllImport("kernel32")] static extern IntPtr OpenThread(uint a, bool i, int t); [DllImport("kernel32")] static extern bool SetThreadPriority(IntPtr h, int p); [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h); public static void Raise(int t, int p) { var h = OpenThread(0x0460, false, t); SetThreadPriority(h, p); CloseHandle(h); } }'
    (Get-Process -Id $PID).PriorityClass = 'High'
    function raise($kind, $main, $steps) { Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | ForEach-Object { $k = if ($_.CommandLine -match '--(page|user32)') { $Matches[1] } else { 'browser' }; if ($k -eq $kind) { $all = (Get-Process -Id $_.ProcessId).Threads | Sort-Object StartTime; foreach ($t in $(if ($main) { $all[0] } else { $all })) { [R]::Raise($t.Id, $steps) } } } }
    foreach ($way in 'parts', 'file') { foreach ($plan in 'as it is', 'pages', 'pages and the main thread of the browser', 'pages and all of the browser', 'pages, and all of the browser two steps', 'only all of the browser') {
        [Ear]::Hide(); Start-Process .\hemo.exe "http://127.0.0.1:8765/crackle.html?who=ours&way=$way"; Start-Sleep 6; [Ear]::Hide(); hands click 300 400 wait 2500
        if ($plan -match '^pages') { raise page $false 1 }; if ($plan -match 'main thread') { raise browser $true 1 } elseif ($plan -match 'two steps') { raise browser $false 2 } elseif ($plan -match 'all of') { raise browser $false 1 }
        foreach ($n in 2, 4) { $p = Start-Process .\spin.exe "$($n * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1; "$way, $plan, $($n * $cores) threads: $([Ear]::Hear(9))"; Stop-Process $p -Force; Start-Sleep 1 }
        Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
    Stop-Process $server -Force; exit 0
}
# ONLY='stops 90 300 1000': only the main thread, for so long each. ONLY=stops: a tone for a minute in old/ and next/: left alone, with the whole browser process stopped for 70 ms once a second, and with only its main thread stopped (vert-ears, #72: does the sound skip if the browser hears late that a bit of it is over?).
if ($env:ONLY -match '^stops') { $holds = @($env:ONLY -split ' ' | Select-Object -Skip 1)
    Add-Type @"
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Halt {
  [DllImport("ntdll")] static extern int NtSuspendProcess(IntPtr p); [DllImport("ntdll")] static extern int NtResumeProcess(IntPtr p); [DllImport("winmm")] static extern uint timeBeginPeriod(uint ms);
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint a, bool i, int id); [DllImport("kernel32")] static extern IntPtr OpenThread(uint a, bool i, int id); [DllImport("kernel32")] static extern uint SuspendThread(IntPtr h); [DllImport("kernel32")] static extern uint ResumeThread(IntPtr h);
  static volatile bool on; static Thread t; public static int Times;
  public static void Begin(int process, int thread, int ms, int each) { on = true; Times = 0; t = new Thread(() => { timeBeginPeriod(1); IntPtr p = OpenProcess(0x800, false, process), h = thread == 0 ? IntPtr.Zero : OpenThread(2, false, thread); while (on) { if (thread == 0) NtSuspendProcess(p); else SuspendThread(h); Thread.Sleep(ms); if (thread == 0) NtResumeProcess(p); else ResumeThread(h); Times++; Thread.Sleep(each - ms); } }); t.Priority = ThreadPriority.Highest; t.Start(); }
  public static void End() { on = false; t.Join(); } }
"@
    foreach ($x in 'old', 'next') { $z = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($z) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $z.FullName -C "p-$x"; "${x}: $(& ".\p-$x\hemo.exe" --version)" } }
    foreach ($way in 'parts', 'file') { foreach ($x in 'old', 'next') { if (-not (Test-Path "p-$x\hemo.exe")) { continue }; $env:LOCALAPPDATA = "$PWD\d-$x"; mkdir $env:LOCALAPPDATA -Force | Out-Null; [Ear]::Hide(); Start-Process ".\p-$x\hemo.exe" "http://127.0.0.1:8765/crackle.html?who=$x&way=$way"; Start-Sleep 7; [Ear]::Hide(); hands click 300 400 wait 2500
        $b = Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object { $_.CommandLine -notmatch '--(page|user32|films)' } | Select-Object -First 1; $main = ((Get-Process -Id $b.ProcessId).Threads | Sort-Object StartTime | Select-Object -First 1).Id
        "$way, $x, left alone: $([Ear]::Hear(60))"; foreach ($ms in $holds) { [Halt]::Begin($b.ProcessId, $main, $ms, [Math]::Max(1000, 2 * $ms)); "$way, $x, its main thread held for $ms ms: $([Ear]::Hear(60)); held $([Halt]::Times) times"; [Halt]::End(); Start-Sleep 2 }; if (-not $holds) { foreach ($ms in 70, 90) { [Halt]::Begin($b.ProcessId, 0, $ms, 1000); "$way, $x, the process stopped for $ms ms: $([Ear]::Hear(60)); stopped $([Halt]::Times) times"; [Halt]::End(); Start-Sleep 2; [Halt]::Begin($b.ProcessId, $main, $ms, 1000); "$way, $x, its main thread stopped for $ms ms: $([Ear]::Hear(60)); stopped $([Halt]::Times) times"; [Halt]::End(); Start-Sleep 2 } }
        Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
    Get-Content $log | Where-Object { $_ -match '^### \d' } | Select-Object -First 20; Stop-Process $server -Force; exit 0
}
# ONLY=echo: what plays comes back by the microphone, as the cable of the sound card that pretends has it: with the page's wish to leave it out, and without; with the voice of somebody (another program) over it. Then the device goes while a tone plays and comes back, and somebody quits in the middle.
if ($env:ONLY -eq 'echo') {
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
    function press($name) { $all = [System.Windows.Automation.AutomationElement]::RootElement.FindAll('Descendants', (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::NameProperty), $name)); foreach ($x in $all) { try { $x.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke(); return "pressed $name" } catch { } }; "no $name" }
    foreach ($root in 'HKCU:', 'HKLM:') { foreach ($k in 'microphone', 'microphone\NonPackaged') { $r = "$root\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\$k"; New-Item $r -Force -ErrorAction SilentlyContinue | Out-Null; Set-ItemProperty $r Value Allow -ErrorAction SilentlyContinue } }
    # The voice: three seconds of another tone that comes and goes, by another program.
    python -c "import wave, struct, math; w = wave.open('voice.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(48000); w.writeframes(b''.join(struct.pack('<h', int(9000 * math.sin(i / 48000 * 1000 * 2 * math.pi) * (i // 9600 % 2))) for i in range(48000 * 3)))"
    foreach ($x in 'old', 'next') { $z = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($z) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $z.FullName -C "p-$x"; "${x}: $(& ".\p-$x\hemo.exe" --version)" } }
    foreach ($who in 'old', 'next', 'edge') { if ($who -ne 'edge' -and -not (Test-Path "p-$who\hemo.exe")) { continue }; $env:LOCALAPPDATA = "$PWD\d-$who"; mkdir $env:LOCALAPPDATA -Force | Out-Null
        foreach ($leave in 0, 1) { "=== $who, $(if ($leave) { 'the page wants what plays left out' } else { 'all that the microphone hears' })"; [Ear]::Hide(); $url = "http://127.0.0.1:8765/echo.html?who=$who&leave=$leave"; if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\echo --no-first-run --no-default-browser-check --use-fake-ui-for-media-stream --window-position=0,0 --window-size=900,700 `"$url`"" } else { Start-Process ".\p-$who\hemo.exe" $url }
            Start-Sleep 7; [Ear]::Hide(); hands click 300 400 wait 2500; if ($who -ne 'edge') { "  $(press 'Allow')" }; Start-Sleep 9; $v = New-Object System.Media.SoundPlayer "$PWD\voice.wav"; $v.PlayLooping(); Start-Sleep 7; $v.Stop(); Start-Sleep 1; [Hands]::Shot("$PWD\out\echo-$who-$leave.png"); Get-Content $log | Where-Object { $_ -match "^### echo $who $leave " } | ForEach-Object { "  $($_ -replace '^### echo \S+ \d ', '')" }
            Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
    # As "Don't allow" in the settings for sound: programs hear the same as when somebody pulls the headphones out.
    # In a program of its own: .NET has one wrapper for each object of Windows, and [Ear] could not have it any more.
    Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\card.exe" @"
using System; using System.Runtime.InteropServices;
[ComImport, Guid("870af99c-171d-4f9e-af0d-e63df40c2bc9")] class Policy { }
[ComImport, Guid("f8679f50-850a-41cf-9c72-430f290290c8"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IPolicy { void a(); void b(); void c(); void d(); void e(); void f(); void g(); void h(); void i(); void j(); void k(); [PreserveSig] int Show([MarshalAs(UnmanagedType.LPWStr)] string id, short on); }
[ComImport, Guid("A95664D2-9614-4F35-A746-DE8DB63617E6"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IEvery { [PreserveSig] int All(int flow, uint states, out IMany all); [PreserveSig] int Usual(int flow, int role, out IDevice d); }
[ComImport, Guid("0BD7A1BE-7A1A-44DB-8397-CC5392387B5E"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IMany { [PreserveSig] int Count(out uint n); [PreserveSig] int Item(uint i, out IDevice d); }
[ComImport, Guid("D666063F-1587-4E43-81F1-B948E807363F"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)] interface IDevice { void a(); void b(); [PreserveSig] int Id([MarshalAs(UnmanagedType.LPWStr)] out string id); [PreserveSig] int State(out int state); }
public static class Card { public static void Main(string[] a) { Console.WriteLine(a[0] == "left" ? Left().ToString() : Show(a[0] == "on")); } const string KEPT = "card-id.txt"; public static string Show(bool on) { string id; if (System.IO.File.Exists(KEPT)) id = System.IO.File.ReadAllText(KEPT); else { IDevice d; int r = ((IEvery)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")))).Usual(0, 0, out d); if (r != 0) return "no device " + r.ToString("x"); d.Id(out id); System.IO.File.WriteAllText(KEPT, id); } return "0x" + ((IPolicy)new Policy()).Show(id, (short)(on ? 1 : 0)).ToString("x"); }
  public static int Left() { IMany m; uint n; ((IEvery)Activator.CreateInstance(Type.GetTypeFromCLSID(new Guid("BCDE0395-E52F-467C-8E3D-C4579291692E")))).All(0, 1, out m); m.Count(out n); return (int)n; } }
"@
    "devices to play on: $(.\card.exe left)"
    foreach ($who in 'old', 'next') { if (-not (Test-Path "p-$who\hemo.exe")) { continue }; $env:LOCALAPPDATA = "$PWD\d-$who"; "=== $who, the device goes and comes back"; [Ear]::Hide(); Start-Process ".\p-$who\hemo.exe" "http://127.0.0.1:8765/crackle.html?who=$who&way=parts"; Start-Sleep 7; [Ear]::Hide(); hands click 300 400 wait 2500; "  before: $([Ear]::Hear(5))"
        $r = .\card.exe off; Start-Sleep 5; "  gone ($r), $(.\card.exe left) left: $([Ear]::Hear(2)); $(@(Get-Process hemo -ErrorAction SilentlyContinue).Count) processes"; $r = .\card.exe on; "  and back ($r), $(.\card.exe left) left"; foreach ($k in 1..6) { Start-Sleep 3; $h = [Ear]::Hear(3); "  back for $($k * 6 - 3) s: $h"; if ($h -match 'holes') { break } }
        [Hands]::Restore(); $c = [Diagnostics.Stopwatch]::StartNew(); hands key ctrl+shift+q; while ((Get-Process hemo -ErrorAction SilentlyContinue) -and $c.ElapsedMilliseconds -lt 9000) { Start-Sleep -Milliseconds 20 }; "  quit in the middle: all gone after $($c.ElapsedMilliseconds) ms, $(@(Get-Process hemo -ErrorAction SilentlyContinue).Count) left"; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
    Stop-Process $server -Force; exit 0
}
# ONLY=behind: the tone comes from a tab that lies behind another one, as music mostly does.
$behind = $env:ONLY -eq 'behind'
# ONLY=film: the page plays a film as well, one of those that lie in old/ (probe-tubefilms).
$ways = if ($env:ONLY -eq 'film') { mkdir .github\probe\films -Force | Out-Null; Get-ChildItem old -Recurse -File | Copy-Item -Destination .github\probe\films; 'film-parts', 'film-file' } else { 'parts', 'file' }
foreach ($way in $ways) { foreach ($who in 'edge', 'ours') {
    [Ear]::Hide(); $url = "http://127.0.0.1:8765/crackle.html?who=$who&way=$way"; if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\crackle --no-first-run --no-default-browser-check --window-position=0,0 --window-size=700,600 `"$url`"" } else { Start-Process .\hemo.exe $url }
    Start-Sleep 7; [Ear]::Hide(); hands click 300 400 wait 2500; if ($behind) { hands key ctrl+t wait 2500; [Hands]::Shot("$PWD\out\$who-$way.png") }; "$way, $who, quiet: $([Ear]::Hear(8))"
    foreach ($n in 1, 2, 4) { $p = Start-Process .\spin.exe "$($n * $cores)" -PassThru -WindowStyle Hidden; Start-Sleep 1; "$way, $who, $($n * $cores) threads spin: $([Ear]::Hear(12))"; Stop-Process $p -Force; Start-Sleep 1 }
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
} }
Get-Content $log | Where-Object { $_ -match '^### \d' } | Select-Object -First 60; Stop-Process $server -Force; exit 0
