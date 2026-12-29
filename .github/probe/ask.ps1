# Who asks Windows not to go to sleep by itself: while a page is open, while a file downloads, after that, and while a film plays? Ours and Edge, by powercfg /requests.
mkdir out -Force | Out-Null; $server = Start-Process python '.github\probe\slow.py' -PassThru -WindowStyle Hidden; Start-Sleep 3
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)" }
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
function say($what) { $all = (& powercfg.exe /requests | Out-String) -split "`r?`n" | Where-Object { $_.Trim() -and $_ -notmatch '^None' }; $kind = ''; $lines = foreach ($l in $all) { if ($l -match '^([A-Z]+):') { $kind = $Matches[1] } else { "$kind $($l.Trim())" } }; "  $what`: $(if ($lines | Where-Object { $_ -match 'hemo|edge|PROCESS' }) { ($lines | Where-Object { $_ -notmatch 'SrvHost|srvnet' }) -join ' | ' } else { 'nobody' })" }
foreach ($who in 'edge', 'ours') {
    if ($who -eq 'ours' -and !$zip) { continue }; "=== $who"
    function go($url) { if ($who -eq 'edge') { Start-Process $edge "--user-data-dir=$env:TEMP\awake --no-first-run --no-default-browser-check $url" } else { Start-Process .\hemo.exe $url } }
    go 'http://127.0.0.1:8765/a.html'; Start-Sleep 9; say 'a page is open'; go 'http://127.0.0.1:8765/slow.bin'; Start-Sleep 7; say 'a file comes, after 7 s'; Start-Sleep 9; say 'after 16 s'; Start-Sleep 14; say 'it is there'; go 'http://127.0.0.1:8765/film.html'; Start-Sleep 9; say 'a film plays'
    Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 3; say 'closed'
}
Stop-Process $server -Force; exit 0
