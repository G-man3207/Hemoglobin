# WHAT SOMEBODY HAD BEGUN TO WRITE, THE NEXT DAY (fresh-drafts, 0.11): a form filled in with real keys, and then: quit and "Reopen the last tabs", quit with "Open my last tabs" on, the browser ends in the middle, Windows ends the session, an update from old/. What is there again, who is still signed in, and can anybody read it on the disk? Chrome beside it. ONLY: some of 'reopen open crash ends update private chrome'.
$env:ONLY = 'reopen open chrome'
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null; $mine = @("$env:ONLY" -split ' ' | Where-Object { $_ }); if (-not $mine) { $mine = 'reopen', 'open', 'crash', 'ends', 'update', 'private', 'chrome' }
Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $shots = 0; function shot($what) { $script:shots++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:shots)-$what.png") }
Add-Type 'using System; using System.Runtime.InteropServices; public static class Breaks { [DllImport("kernel32")] static extern IntPtr OpenProcess(uint what, bool inherits, int id); [DllImport("kernel32")] static extern bool TerminateProcess(IntPtr p, uint code); public static bool It(int id) { return TerminateProcess(OpenProcess(1, false, id), 0xC0000005); } }'
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class Ends {
  delegate bool Each(IntPtr w, IntPtr x);
  [DllImport("user32")] static extern bool EnumWindows(Each f, IntPtr x);
  [DllImport("user32", CharSet = CharSet.Unicode)] static extern int GetClassNameW(IntPtr w, StringBuilder s, int n);
  [DllImport("user32")] static extern int GetWindowThreadProcessId(IntPtr w, out int id);
  [DllImport("user32")] static extern IntPtr SendMessageTimeoutW(IntPtr w, uint m, IntPtr a, IntPtr b, uint how, uint ms, out IntPtr answer);
  [DllImport("kernel32")] static extern IntPtr OpenProcess(uint what, bool inherits, int id);
  [DllImport("kernel32", CharSet = CharSet.Unicode)] static extern int GetApplicationRestartSettings(IntPtr p, StringBuilder s, ref int n, out int flags);
  static List<IntPtr> All() { var all = new List<IntPtr>(); EnumWindows((w, x) => { var s = new StringBuilder(64); GetClassNameW(w, s, 64); if (s.ToString() == "Hemoglobin") all.Add(w); return true; }, IntPtr.Zero); return all; }
  public static string Words() { foreach (var w in All()) { int id, n = 1024, flags; GetWindowThreadProcessId(w, out id); var s = new StringBuilder(1024); if (GetApplicationRestartSettings(OpenProcess(0x410, false, id), s, ref n, out flags) == 0) return s.ToString(); } return ""; }
  public static string Session() { var o = new StringBuilder(); var all = All(); foreach (var w in all) { IntPtr a; SendMessageTimeoutW(w, 0x11, IntPtr.Zero, new IntPtr(unchecked((int)0x80000000)), 0, 5000, out a); o.Append(a + " "); } foreach (var w in all) { IntPtr a; SendMessageTimeoutW(w, 0x16, new IntPtr(1), new IntPtr(unchecked((int)0x80000000)), 0, 5000, out a); } return o.ToString(); } }
'@
$asks = @(Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue); if ($asks) { $asks | Stop-Process -Force; Start-Sleep 4; [System.Windows.Forms.SendKeys]::SendWait('{ESC}'); Start-Sleep 1 }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding ascii; $server = Start-Process python ".github\probe\drafts.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2; $at = 'http://127.0.0.1:8765'; [Console]::OutputEncoding = [Text.Encoding]::UTF8
function lines { @(Get-Content $log -Encoding UTF8 | Where-Object { $_ }) }
function windowed($folder) { $program = [IO.File]::ReadAllBytes("$folder\hemo.exe"); $at = [BitConverter]::ToInt32($program, 60) + 92; $program[$at] = 2; [IO.File]::WriteAllBytes("$folder\Hemoglobin.exe", $program) }
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; windowed "$PWD\p-$x"; "${x}: $(& ".\p-$x\hemo.exe" --version)" } }
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; $real = $env:LOCALAPPDATA
function gone($p) { foreach ($i in 1..60) { if (-not (Get-Process $p -ErrorAction SilentlyContinue)) { break }; Start-Sleep -Milliseconds 200 }; $left = @(Get-Process $p -ErrorAction SilentlyContinue); if ($left) { "  $($left.Count) processes had to be ended"; $left | Stop-Process -Force -ErrorAction SilentlyContinue }; Start-Sleep 2 }
function go($x, $more) { $env:LOCALAPPDATA = "$PWD\d-$part"; if ($more) { Start-Process "$PWD\p-$x\Hemoglobin.exe" $more } else { Start-Process "$PWD\p-$x\Hemoglobin.exe" }; $env:LOCALAPPDATA = $real; Start-Sleep 7; [Hands]::Restore(); Start-Sleep 1 }
# The first tab is filled in, the second has one line and is in front.
function fill { foreach ($w in 'Fredrika Lund', 'The soup is warm', ' ', 'P', '01152027') { hands type $w wait 120 key f9 wait 120 }; hands key right key right key right wait 120 key f9 wait 120; foreach ($w in 'Draft of a letter', 'geheim-77', '481516', '4111111111111111') { hands type $w wait 120; if ($w -notmatch '^4111') { hands key f9 wait 120 } }; hands key f8 wait 900 }
function write_all { hands click 700 420 wait 200 key f5 wait 2500; fill; hands key ctrl+t wait 900 key ctrl+l wait 300 type "$at/form?second" key enter wait 2500 type 'Second draft' key f8 wait 900 }
# What came since the mark, and what the files of the profile say to anybody who reads them.
function news($what) { "  ${what}: in front $([Hands]::Front())"; $now = lines; for ($i = $script:mark; $i -lt $now.Count; $i++) { "      $($now[$i])" }; $script:mark = $now.Count }
function told { $all = @(Get-ChildItem "$PWD\d-$part" -Recurse -File -ErrorAction SilentlyContinue); $found = @(); foreach ($f in $all) { try { $b = [Text.Encoding]::GetEncoding(28591).GetString([IO.File]::ReadAllBytes($f.FullName)) } catch { $found += "$($f.Name) can't be read"; continue }
    foreach ($w in 'Fredrika', 'soup is', 'Draft of', 'geheim-77', '481516', '4111111111111111', '3 pears', 'Second draft') { if ($b.Contains($w) -or $b.Contains(($w.ToCharArray() -join "`0"))) { $found += "'$w' in $($f.Name)" } } }
  "  on the disk, $($all.Count) files: $(if ($found) { $found -join ', ' } else { 'nothing of it can be read' })"; "    $(($all | Where-Object { $_.Name -match '^(tabs|key|held|drafts|cookies)' } | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')" }
function quit { hands key ctrl+shift+q wait 1200; shot "$part-quit"; gone 'Hemoglobin' }
function first_tab { hands key ctrl+1 wait 4500 }
function reopens($is) { $own = "$PWD\d-$part\Hemoglobin\Profiles\default"; mkdir $own -Force | Out-Null; [IO.File]::WriteAllText("$own\reopens", "$is`n") }
foreach ($part in $mine) { "=== $part"; $script:mark = (lines).Count
  try { switch ($part) {
    'reopen' { reopens 'off'; go 'next' "$at/form?first"; write_all; news 'written'; shot 'reopen-written'; quit; told; go 'next'; shot 'reopen-offer'; hands key down wait 400 key enter wait 5000; news 'by the button'; first_tab; news 'the first tab'; shot 'reopen-there'; quit }
    'open' { reopens 'on'; go 'next' "$at/form?first"; write_all; news 'written'; quit; told; go 'next'; news 'by itself'; first_tab; news 'the first tab'; shot 'open-there'; quit }
    'crash' { reopens 'on'; go 'next' "$at/form?first"; write_all; Start-Sleep 24; news 'written, and 24 s later'; $b = Get-CimInstance Win32_Process -Filter "Name='Hemoglobin.exe'" | Where-Object { $_.CommandLine -notmatch '--(page|user32)' } | Select-Object -First 1; "  the browser breaks: $([Breaks]::It($b.ProcessId))"; Start-Sleep 9; if (-not (Get-Process Hemoglobin -ErrorAction SilentlyContinue)) { '  it stays away, started by hand'; go 'next' }; [Hands]::Restore(); news 'again'; first_tab; news 'the first tab'; shot 'crash-there'; quit; told }
    'ends' { reopens 'off'; go 'next' "$at/form?first"; write_all; news 'written'; $words = [Ends]::Words(); "  Windows would start us with: $words; the answers: $([Ends]::Session())"; gone 'Hemoglobin'; told; go 'next' $words; news 'after signing in again'; first_tab; news 'the first tab'; shot 'ends-there'; quit }
    'update' { reopens 'on'; go 'old' "$at/form?first"; write_all; news 'written in the old one'; quit; go 'next'; news 'the new one, by itself'; first_tab; news 'the first tab'; shot 'update-there'; write_all; $script:mark = (lines).Count; quit; go 'old'; news 'and the old one again'; shot 'update-back'; quit }
    'private' { reopens 'on'; go 'next' @('--private', "$at/form?first"); write_all; news 'written'; shot 'private'; quit; told; go 'next'; news 'the next day'; quit }
    'chrome' { $c = @("--user-data-dir=$PWD\d-chrome", '--no-first-run', '--no-default-browser-check'); $exe = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; Start-Process $exe ($c + "$at/form?first"); Start-Sleep 8; $w = Get-Process chrome | Where-Object MainWindowTitle | Select-Object -First 1; if ($w) { $null = (New-Object -ComObject WScript.Shell).AppActivate($w.Id) }; write_all; news 'written'; hands key alt+f wait 900 key x wait 1500; gone 'chrome'; told; Start-Process $exe ($c + '--restore-last-session'); Start-Sleep 9; news 'the next day'; first_tab; news 'the first tab'; shot 'chrome-there'; hands key alt+f wait 900 key x wait 1500; gone 'chrome' }
  } } catch { "  STOPPED: $($_.Exception.InnerException.Message) $($_.Exception.Message)"; shot "$part-stopped" }
  Get-Process Hemoglobin, chrome -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 2 }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
