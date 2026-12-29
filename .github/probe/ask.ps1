# The computer's memory is full: all of a browser may take 900 MB together (a job of Windows), and a page takes more and more, by arrays or by objects. Is it only that page that goes, what does one see, and can one go on in another tab? Ours beside Edge.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class J {
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)] struct Start { public int size; public string a, b, c; public int x, y, w, h, cx, cy, fill, flags; public short show, more; public IntPtr r, i, o, e; } [StructLayout(LayoutKind.Sequential)] struct Made { public IntPtr p, t; public int pid, tid; }
  [DllImport("kernel32", CharSet = CharSet.Unicode, SetLastError = true)] static extern bool CreateProcessW(string app, StringBuilder line, IntPtr a, IntPtr b, bool i, uint flags, IntPtr env, string dir, ref Start s, out Made m); [DllImport("kernel32")] static extern IntPtr CreateJobObjectW(IntPtr a, IntPtr n); [DllImport("kernel32", SetLastError = true)] static extern bool AssignProcessToJobObject(IntPtr j, IntPtr p); [DllImport("kernel32")] static extern int ResumeThread(IntPtr t); [DllImport("kernel32", SetLastError = true)] static extern bool SetInformationJobObject(IntPtr j, int what, byte[] about, int size); [DllImport("kernel32")] static extern bool QueryInformationJobObject(IntPtr j, int what, byte[] about, int size, IntPtr n); [DllImport("kernel32")] static extern bool TerminateJobObject(IntPtr j, uint code); [DllImport("kernel32")] static extern bool GetExitCodeProcess(IntPtr p, out uint code);
  public static IntPtr Job, Main;
  /// Starts it so that all its processes together may take so many MB.
  public static string Run(string line, long mb) { Job = CreateJobObjectW(IntPtr.Zero, IntPtr.Zero); var about = new byte[144]; BitConverter.GetBytes(0x200u).CopyTo(about, 16); BitConverter.GetBytes(mb << 20).CopyTo(about, 120); if (!SetInformationJobObject(Job, 9, about, 144)) return "no limit: " + Marshal.GetLastWin32Error();
    var s = new Start { size = Marshal.SizeOf(typeof(Start)) }; Made m; if (!CreateProcessW(null, new StringBuilder(line), IntPtr.Zero, IntPtr.Zero, false, 4, IntPtr.Zero, null, ref s, out m)) return "no start: " + Marshal.GetLastWin32Error(); if (!AssignProcessToJobObject(Job, m.p)) return "not in it: " + Marshal.GetLastWin32Error(); ResumeThread(m.t); Main = m.p; return "started"; }
  /// The most that all of them took together, and how many there are.
  public static string Peak() { var a = new byte[144]; QueryInformationJobObject(Job, 9, a, 144, IntPtr.Zero); var b = new byte[48]; QueryInformationJobObject(Job, 1, b, 48, IntPtr.Zero); return (BitConverter.ToInt64(a, 136) >> 20) + " MB at the most, " + BitConverter.ToInt32(b, 40) + " processes"; }
  public static string First() { uint c; GetExitCodeProcess(Main, out c); return c == 259 ? "the browser runs" : "THE BROWSER IS GONE, code " + c.ToString("X"); }
  public static void End() { TerminateJobObject(Job, 1); }
}
"@
[Hands]::Sharp(); $server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory .github\probe' -PassThru -WindowStyle Hidden; Start-Sleep 2; '<title>calm</title><h1>A calm page</h1>' | Set-Content .github\probe\calm.html
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; $A = [System.Windows.Automation.AutomationElement]
function window($class) { foreach ($w in $A::RootElement.FindAll('Children', [System.Windows.Automation.PropertyCondition]::new($A::ClassNameProperty, $class))) { if ($w.Current.Name) { return $w } } }
function tabs($w) { @($w.FindAll('Descendants', [System.Windows.Automation.PropertyCondition]::new($A::ControlTypeProperty, [System.Windows.Automation.ControlType]::TabItem)) | ForEach-Object { $_.Current.Name }) -join ' | ' }
foreach ($page in 'eat', 'grow') { foreach ($who in 'ours', 'edge') { "=== $page.html in $who"; $limit = if ($env:MB) { [int]$env:MB } else { 900 }
  $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$env:TEMP\full-$(Get-Random)"; mkdir $env:LOCALAPPDATA | Out-Null; $class = if ($who -eq 'ours') { 'Hemoglobin' } else { 'Chrome_WidgetWin_1' }
  $urls = "http://127.0.0.1:8765/calm.html http://127.0.0.1:8765/$page.html"; $line = if ($who -eq 'ours') { '"{0}\hemo.exe" {1}' -f $PWD, $urls } else { '"{0}" --user-data-dir={1}\full-{2} --no-first-run --no-default-browser-check {3}' -f $edge, $env:TEMP, $page, $urls }
  "  $([J]::Run($line, $limit))"; $env:LOCALAPPDATA = $was
  $clock = [System.Diagnostics.Stopwatch]::StartNew(); $last = ''; while ($clock.ElapsedMilliseconds -lt 45000) { Start-Sleep -Milliseconds 500; $w = window $class; $name = if ($w) { $w.Current.Name } else { 'no window' }; $is = "$($name -replace '\d+', 'N')"; if ($is -ne $last) { "  after $([int]($clock.ElapsedMilliseconds / 1000)) s: $name; $([J]::First())"; $last = $is } }
  "  then: $name; $([J]::First()); $([J]::Peak())"; [Hands]::Shot("$PWD\out\$page-$who-1.png")
  if ($w) { "  tabs: $(tabs $w)"; try { $w.SetFocus() } catch { }; Start-Sleep 1; [System.Windows.Forms.SendKeys]::SendWait('^t'); Start-Sleep 2; [System.Windows.Forms.SendKeys]::SendWait('http://127.0.0.1:8765/calm.html?again{ENTER}'); Start-Sleep 5; $w = window $class; "  a new tab: $(if ($w) { "$($w.Current.Name); $(tabs $w)" } else { 'no window' }); $([J]::First())"; [Hands]::Shot("$PWD\out\$page-$who-2.png") }
  [J]::End(); Get-Process msedge, hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 } }
Stop-Process $server -Force; exit 0
