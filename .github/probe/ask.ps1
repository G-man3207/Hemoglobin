# How often the clock of the computer ticks while a browser rests, while its timers run, and afterwards: each tick wakes the processor, 64 times a second or 1,000. And how exact timers of pages are. Ours beside Chrome.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type 'using System.Runtime.InteropServices; public static class T { [DllImport("ntdll")] static extern int NtQueryTimerResolution(out uint most, out uint least, out uint now); public static double Now() { uint a, b, c; NtQueryTimerResolution(out a, out b, out c); return c / 10000.0; } }'
[Hands]::Sharp()
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding ascii
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
function ticks($s = 10) { $all = @{}; foreach ($i in 1..($s * 10)) { $x = '{0:0.0} ms' -f [T]::Now(); $all[$x] = 1 + $all[$x]; Start-Sleep -Milliseconds 100 }; ($all.GetEnumerator() | Sort-Object Value -Descending | ForEach-Object { "$($_.Key) in $([int](100 * $_.Value / ($s * 10))) %" }) -join ', ' }
function asked($name) {
  $null = powercfg /energy /duration 8 /output "$PWD\out\energy-$name.html"; $t = (Get-Content "$PWD\out\energy-$name.html" -Raw) -replace '<[^>]+>', ' ' -replace '\s+', ' '
  $who = [regex]::Matches($t, 'Requested Period (\d+) Requesting Process ID (\d+) Requesting Process Path (\S+)') | ForEach-Object { "$($_.Groups[3].Value -replace '.*\\') $($_.Groups[2].Value) wants $([int]$_.Groups[1].Value / 10000) ms" }; "    who asks: $(if ($who) { $who -join '; ' } else { 'nobody' })"
}
function posted { @(Get-Content $log | Where-Object { $_ -and $_ -notmatch '^### ' }) }
function through($who, $open) {
  "=== $who"; & $open 'http://127.0.0.1:8765/clock.html'; Start-Sleep 20
  "  at rest: $(ticks)"; asked $who
  $had = (posted).Count; & $open "http://127.0.0.1:8765/clock.html?timers&$who"; Start-Sleep 2; "  while timers of a page run: $(ticks 4)"
  foreach ($i in 1..300) { if ((posted).Count -gt $had) { break }; Start-Sleep -Milliseconds 100 }; "  $((posted)[-1])"
  Start-Sleep 4; "  4 s later: $(ticks)"
}
"nothing runs: $(ticks)"; asked 'nothing'
through 'ours' { param($url) Start-Process .\hemo.exe $url }
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; "nothing runs: $(ticks 3)"
$chrome = "$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
through 'chrome' { param($url) Start-Process $chrome "--no-first-run --no-default-browser-check --user-data-dir=$PWD\p $url" }
Get-Process chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force
exit 0
