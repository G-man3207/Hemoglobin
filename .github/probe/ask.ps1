# How long the pointer has the ring that says that a program starts: at the start, at a new tab, at websites that get processes of their own. Of the installed program, since Windows shows
# it for programs with windows alone, which hemo.exe is not for it. First the newest release by the public line, then the build in next/ in its place, then Edge.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Ring {
  [StructLayout(LayoutKind.Sequential)] struct Info { public int size, flags; public IntPtr cursor; public int x, y; }
  [DllImport("user32")] static extern bool GetCursorInfo(ref Info i);
  [DllImport("user32")] static extern IntPtr LoadCursorW(IntPtr module, IntPtr id);
  public static string For(int ms) {
    IntPtr ring = LoadCursorW(IntPtr.Zero, (IntPtr)32650), glass = LoadCursorW(IntPtr.Zero, (IntPtr)32514);
    var t = System.Diagnostics.Stopwatch.StartNew(); long all = 0, at = 0, first = -1, last = -1; int looks = 0, unseen = 0;
    while (t.ElapsedMilliseconds < ms) {
      var i = new Info(); i.size = Marshal.SizeOf(i); bool ok = GetCursorInfo(ref i); long now = t.ElapsedMilliseconds; looks++; if (!ok || i.flags != 1) unseen++;
      if (i.cursor == ring || i.cursor == glass) { all += now - at; if (first < 0) first = now; last = now; }
      at = now; System.Threading.Thread.Sleep(5);
    }
    return all + " of " + ms + " ms" + (first < 0 ? "" : ", from " + first + " to " + last) + (unseen > 0 ? " (no pointer in " + unseen + " of " + looks + " looks)" : "");
  }
}
"@
[Hands]::Sharp()
$n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$sites = 'https://example.com', 'https://www.iana.org', 'https://en.wikipedia.org/wiki/Hemoglobin', 'https://www.rfc-editor.org', 'https://www.gnu.org'
# Which processes began since the last look, and how many milliseconds ago: whoever has the ring is among them.
$seen = @{}
function began { $now = Get-Date; $all = Get-CimInstance Win32_Process; $new = $all | Where-Object { -not $seen["$($_.ProcessId) $($_.CreationDate)"] }; foreach ($p in $new) { $seen["$($p.ProcessId) $($p.CreationDate)"] = 1 }; ($new | ForEach-Object { "$($_.Name) of $((Get-Process -Id $_.ParentProcessId -ErrorAction SilentlyContinue).Name) $([int]($now - $_.CreationDate).TotalMilliseconds) ms ago" }) -join ', ' }
function rings($who) {
    hands wait 3000 move 500 420 by 1 1 wait 300; "  $who, nobody does anything: $([Ring]::For(1500)); began: $(began)"
    hands key ctrl+t; "  $who, a new tab: $([Ring]::For(3000)); began: $(began)"; shot "$who-tab"
    foreach ($x in $sites) { hands key ctrl+l wait 200 type $x key enter; "  $who, $x`: $([Ring]::For(4000)); began: $(began)" }; shot "$who-site"
}
function start_ours($who) {
    $link = "$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"; Start-Process $link; "  $who, the start: $([Ring]::For(4000))"
    rings $who; "  title: $([Hands]::Title())"; $r = [Hands]::Place(); hands click ($r.Width - 23) 18 wait 2500
    Get-Process Hemoglobin, hemo -ErrorAction SilentlyContinue | Stop-Process -Force
}
$null = began
irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex
[System.Windows.Forms.Cursor]::Position = New-Object System.Drawing.Point 640, 460
$to = "$env:LOCALAPPDATA\Programs\Hemoglobin"
"--- released: $(hemo --version)"; start_ours 'released'
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1
if ($zip) {
    & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $to hemo.exe
    # As install.ps1 does it: the same program, but one with windows for Windows.
    $program = [IO.File]::ReadAllBytes("$to\hemo.exe"); $program[[BitConverter]::ToInt32($program, 60) + 92] = 2; [IO.File]::WriteAllBytes("$to\Hemoglobin.exe", $program)
    "--- next: $(hemo --version)"; $null = began; start_ours 'next'; start_ours 'next once more'
}
"--- Edge"
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
Start-Process $edge "--user-data-dir=$env:TEMP\edge-ring --no-first-run --no-default-browser-check about:blank"; "  Edge, the start: $([Ring]::For(4000))"
rings 'Edge'
Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
