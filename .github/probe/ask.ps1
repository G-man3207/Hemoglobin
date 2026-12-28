# The very first start of a program that Windows has never seen, step by step: when each process begins, when the window comes, and when the page is there. Then again, as another copy, with another profile, and without the watching of Defender.
$env:ONLY = 'fonts'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type @"
using System; using System.Runtime.InteropServices; using System.Text;
public static class C { [DllImport("user32", CharSet = CharSet.Unicode)] static extern IntPtr FindWindowW(string k, string t); [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr w, StringBuilder t, int n); [DllImport("user32")] static extern bool IsWindowVisible(IntPtr w);
  public static string Title() { var w = FindWindowW("Hemoglobin", null); if (w == IntPtr.Zero || !IsWindowVisible(w)) return null; var t = new StringBuilder(300); GetWindowTextW(w, t, 300); return t.ToString(); } }
"@
$n = 0; function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1
"Defender: $((Get-MpComputerStatus -ErrorAction SilentlyContinue | Select-Object RealTimeProtectionEnabled, AntivirusEnabled, IoavProtectionEnabled, BehaviorMonitorEnabled | ConvertTo-Json -Compress)), exclusions: $((Get-MpPreference -ErrorAction SilentlyContinue).ExclusionPath -join ', ')"
$page = 'file:///' + ("$PWD\.github\probe\cold.html" -replace '\\', '/')
function begin_it($name, $exe, $profile) {
  $a = @(); if ($profile) { $a += '--profile', $profile }; $a += $page
  $t0 = Get-Date; Start-Process $exe $a; $w = $null; $l = $null; $seen = @{}
  foreach ($k in 1..1200) {
    $ms = [int]((Get-Date) - $t0).TotalMilliseconds; $t = [C]::Title(); if ($t -and -not $w) { $w = $ms }
    if ($t -match 'Loaded') { $l = $ms; break }; if ($ms -gt 40000) { break }; Start-Sleep -Milliseconds 20
  }
  $all = Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^hemo|^Hemoglobin' } | Sort-Object CreationDate | ForEach-Object { $p = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue; "$(if ($_.CommandLine -match '--(page|user32|serve|share)') { $matches[1] } else { 'browser' }) at $([int]($_.CreationDate - $t0).TotalMilliseconds) ($([int]$p.TotalProcessorTime.TotalMilliseconds) ms of processor)" }
  "${name}: window after $w ms, page after $l ms; $($all -join ', ')"
  $d = Get-Process MsMpEng -ErrorAction SilentlyContinue; if ($d) { "    Defender has used $([int]$d.TotalProcessorTime.TotalSeconds) s so far" }
  Get-Process hemo*, Hemoglobin* -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 3
}
mkdir C:\one, C:\two, C:\three -Force | Out-Null
& "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C C:\one hemo.exe
$f = Get-ChildItem "$env:SystemRoot\Fonts" -Include *.ttf, *.ttc, *.otf -Recurse; "fonts: $($f.Count) files, $([int](($f | Measure-Object Length -Sum).Sum / 1MB)) MB"
# ONLY=fonts: whoever starts after somebody has read all fonts.
if ($env:ONLY -eq 'fonts') { $t = Get-Date; foreach ($x in $f) { $null = [IO.File]::ReadAllBytes($x.FullName) }; "read in $([int]((Get-Date) - $t).TotalMilliseconds) ms" }
begin_it 'the first time' C:\one\hemo.exe
begin_it 'the second time' C:\one\hemo.exe
begin_it 'with a new profile' C:\one\hemo.exe 'fresh'
& "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C C:\two hemo.exe
begin_it 'another copy of the same' C:\two\hemo.exe 'fresh2'
$b = [IO.File]::ReadAllBytes('C:\two\hemo.exe'); $b = $b + [byte[]](1, 2, 3, 4); [IO.File]::WriteAllBytes('C:\three\hemo.exe', $b)
begin_it 'a copy that is another program for whoever looks at its bytes' C:\three\hemo.exe 'fresh3'
begin_it 'that again' C:\three\hemo.exe 'fresh3'
try { Set-MpPreference -DisableRealtimeMonitoring $true -ErrorAction Stop; Start-Sleep 3; "Defender off: $((Get-MpComputerStatus).RealTimeProtectionEnabled)" } catch { "Defender stays: $_" }
$b = $b + [byte[]](9, 8, 7); mkdir C:\four -Force | Out-Null; [IO.File]::WriteAllBytes('C:\four\hemo.exe', $b)
begin_it 'and one more of these without Defender' C:\four\hemo.exe 'fresh4'
exit 0
