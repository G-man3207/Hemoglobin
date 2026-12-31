# WHAT OTHER PROGRAMS SEE THAT COPY A WINDOW, as OBS ("Automatic"), older tools for screenshots and for help from afar do: by GDI out of the window (BitBlt), and by PrintWindow, without and with PW_RENDERFULLCONTENT. A page has another colour every half second, and whoever copies it should see the one that the screen shows. old/, next/, Edge and Chrome.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'; Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp(); Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
Add-Type -ReferencedAssemblies System.Drawing @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class Copies {
  [StructLayout(LayoutKind.Sequential)] public struct Place { public int left, top, right, bottom; } [StructLayout(LayoutKind.Sequential)] public struct Spot { public int x, y; }
  [DllImport("user32")] static extern IntPtr GetDC(IntPtr w); [DllImport("user32")] static extern int ReleaseDC(IntPtr w, IntPtr dc); [DllImport("user32")] static extern bool PrintWindow(IntPtr w, IntPtr dc, uint how); [DllImport("user32")] static extern bool GetClientRect(IntPtr w, out Place p);
  [DllImport("user32")] static extern bool GetWindowRect(IntPtr w, out Place p); [DllImport("user32")] static extern bool ClientToScreen(IntPtr w, ref Spot s); [DllImport("user32")] static extern IntPtr WindowFromPoint(Spot s); [DllImport("user32")] static extern IntPtr GetAncestor(IntPtr w, uint how);
  [DllImport("gdi32")] static extern IntPtr CreateCompatibleDC(IntPtr dc); [DllImport("gdi32")] static extern IntPtr CreateCompatibleBitmap(IntPtr dc, int w, int h); [DllImport("gdi32")] static extern IntPtr SelectObject(IntPtr dc, IntPtr o); [DllImport("gdi32")] static extern bool DeleteObject(IntPtr o); [DllImport("gdi32")] static extern bool DeleteDC(IntPtr dc);
  [DllImport("gdi32")] static extern bool BitBlt(IntPtr to, int x, int y, int w, int h, IntPtr from, int fx, int fy, uint how); [DllImport("gdi32")] static extern uint GetPixel(IntPtr dc, int x, int y);
  // One point of a copy: where 0 is the screen, 1 GDI out of the window, 2 PrintWindow, 3 the same with everything that a card has drawn.
  public static uint Point(IntPtr w, int way) {
    Place c, all; GetClientRect(w, out c); GetWindowRect(w, out all); var s = new Spot { x = c.right / 2, y = c.bottom / 2 }; var at = s; ClientToScreen(w, ref at); int width = all.right - all.left, height = all.bottom - all.top;
    IntPtr screen = GetDC(IntPtr.Zero), dc = CreateCompatibleDC(screen), map = CreateCompatibleBitmap(screen, width, height), was = SelectObject(dc, map); uint got;
    if (way == 0) { BitBlt(dc, 0, 0, 1, 1, screen, at.x, at.y, 0xCC0020); got = GetPixel(dc, 0, 0); }
    else if (way == 1) { IntPtr own = GetDC(w); BitBlt(dc, 0, 0, 1, 1, own, s.x, s.y, 0xCC0020); ReleaseDC(w, own); got = GetPixel(dc, 0, 0); }
    else { PrintWindow(w, dc, way == 2 ? 0u : 2u); got = GetPixel(dc, at.x - all.left, at.y - all.top); }
    SelectObject(dc, was); DeleteObject(map); DeleteDC(dc); ReleaseDC(IntPtr.Zero, screen); return got & 0xFFFFFF; }
  public static bool IsFree(IntPtr w) { Place c; GetClientRect(w, out c); var s = new Spot { x = c.right / 2, y = c.bottom / 2 }; ClientToScreen(w, ref s); return GetAncestor(WindowFromPoint(s), 2) == w; } }
"@
$page = "$PWD\out\copies.html"; "<!doctype html><title>Colours</title><style>body{margin:0}</style><script>const all = ['#c00000', '#00a000', '#0000c0', '#c0c000', '#00c0c0', '#c000c0']; let k = 0; setInterval(() => { document.documentElement.style.background = all[k++ % 6] }, 500)</script>" | Set-Content $page -Encoding ascii
$url = 'file:///' + ($page -replace '\\', '/'); $of = @{ 0xC0 = 0; 0xA000 = 1; 0xC00000 = 2; 0xC0C0 = 3; 0xC0C000 = 4; 0xC000C0 = 5 }; "$((Get-CimInstance Win32_OperatingSystem).Caption)"
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x", "d-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" } }
$who = [ordered]@{ old = "p-old\hemo.exe"; next = "p-next\hemo.exe"; Edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; Chrome = "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" }
foreach ($x in $who.Keys) { if (-not (Test-Path $who[$x])) { continue }; $was = $env:LOCALAPPDATA
  if ($x -in 'old', 'next') { $env:LOCALAPPDATA = "$PWD\d-$x"; $p = Start-Process $who[$x] $url -PassThru; $env:LOCALAPPDATA = $was } else { $p = Start-Process $who[$x] "--user-data-dir=$PWD\d-$x", '--no-first-run', '--no-default-browser-check', '--window-position=20,20', '--window-size=960,680', $url -PassThru }
  Start-Sleep 9; $w = [IntPtr]::Zero; foreach ($i in 1..20) { $q = Get-Process hemo, msedge, chrome -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowTitle -match 'Colours' } | Select-Object -First 1; if ($q) { $w = $q.MainWindowHandle; break }; Start-Sleep -Milliseconds 300 }
  if ($w -eq [IntPtr]::Zero) { "${x}: no window"; continue }; $null = (New-Object -ComObject WScript.Shell).AppActivate($q.Id); Start-Sleep 1; "${x}: $(if ($x -in 'old', 'next') { & $who[$x] --version } else { (Get-Item $who[$x]).VersionInfo.ProductVersion }), its middle is $(if ([Copies]::IsFree($w)) { 'free' } else { 'COVERED' })"
  foreach ($way in 1, 2, 3) { $same = 0; $late = 0; $else = @{}
    foreach ($i in 1..40) { $a = [Copies]::Point($w, 0); $b = [Copies]::Point($w, $way); $c = [Copies]::Point($w, 0); $m = $of[[int]$a]; $n = $of[[int]$b]
      if ($a -eq $c) { if ($a -eq $b) { $same++ } elseif ($null -ne $m -and $null -ne $n -and ($n + 1) % 6 -eq $m) { $late++ } else { $else['{0:X6}' -f $b]++ } }; Start-Sleep -Milliseconds (Get-Random -Minimum 20 -Maximum 90) }
    "  $(('', 'GDI out of the window', 'PrintWindow', 'PrintWindow with everything')[$way]): as on the screen $same times, the colour before $late, something else $(($else.Values | Measure-Object -Sum).Sum + 0)$(if ($else.Count) { " ($(($else.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 4 | ForEach-Object { "$($_.Key) x $($_.Value)" }) -join ', '))" })" }
  [Hands]::Shot("$PWD\out\$x.png"); Get-Process hemo, msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
exit 0
