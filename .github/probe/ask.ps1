# A developer's own server: how long until http://localhost:PORT answers when the server listens on 127.0.0.1 alone, on ::1 alone, on both, or nobody does. Ours (one session, a port that is new each time, and then the same one again), Edge and curl beside it.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
"$((Get-CimInstance Win32_OperatingSystem).Caption), $(.\hemo.exe --version)"
$server = Start-Process python '.github\probe\homes.py' -PassThru -WindowStyle Hidden; Start-Sleep 4
function took($what) { $c = [Diagnostics.Stopwatch]::StartNew(); $said = & $what 2>&1 | Out-String; [int]$c.ElapsedMilliseconds; $script:said = $said }
$null = .\hemo.exe open 'data:text/html,<p>start'
$kinds = [ordered]@{ 'on 127.0.0.1 alone' = 9110; 'on ::1 alone' = 9120; 'on both' = 9130; 'nobody there' = 9140 }
foreach ($k in $kinds.Keys) { $p = $kinds[$k]
  "=== $k"
  "  ours, by the page: $((0..7 | ForEach-Object { $u = "http://localhost:$($p + $_)/"; $null = .\hemo.exe open $u; if ($k -match 'nobody') { '-' } else { (.\hemo.exe eval 'document.body.textContent' | Out-String).Trim() } }) -join ' | ')"
  "  ours, the whole command, ms: $((0..7 | ForEach-Object { $c = [Diagnostics.Stopwatch]::StartNew(); $null = .\hemo.exe --session "s$k$_".Replace(' ', '').Replace(':', '').Replace('.', '') open "http://localhost:$($p + $_)/" 2>&1; [int]$c.ElapsedMilliseconds }) -join ' ')"
  "  ours, 127.0.0.1 by its number, ms: $((0..7 | ForEach-Object { $c = [Diagnostics.Stopwatch]::StartNew(); $null = .\hemo.exe --session "n$k$_".Replace(' ', '').Replace(':', '').Replace('.', '') open "http://127.0.0.1:$($p + $_)/" 2>&1; [int]$c.ElapsedMilliseconds }) -join ' ')"
  if ($k -match 'nobody') { "  what it says: $((.\hemo.exe open "http://localhost:$p/" 2>&1 | Out-String).Trim() -replace '\s+', ' ')" }
  "  curl, ms: $((0..4 | ForEach-Object { $c = [Diagnostics.Stopwatch]::StartNew(); $null = curl.exe -s -o NUL "http://localhost:$($p + $_)/"; [int]$c.ElapsedMilliseconds }) -join ' ')"
  $null = .\hemo.exe quit; $null = .\hemo.exe open 'data:text/html,<p>start' }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
"=== Edge, by the page (a new one each time)"
foreach ($k in $kinds.Keys) { $p = $kinds[$k]; "  $k`: $((0..4 | ForEach-Object { $c = [Diagnostics.Stopwatch]::StartNew(); $o = (& $edge --headless=new --disable-gpu --no-first-run "--user-data-dir=$env:TEMP\homes-$p-$_" --virtual-time-budget=100 --dump-dom "http://localhost:$($p + $_)/" 2>$null | Out-String); $m = [regex]::Match($o, 'connect \d+ ms, answer after \d+ ms'); "$(if ($m.Success) { $m.Value } else { 'no page' }) (whole $([int]$c.ElapsedMilliseconds))" }) -join ' | ')" }
Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
