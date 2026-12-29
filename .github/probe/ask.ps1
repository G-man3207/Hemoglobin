# Do Workers in threads of their own do on Windows what they do on Linux? The 31 checks of all.html, how quick the kernels are in 1, 2 and 4 Workers at once, and what a hand-over costs: exp/threads.
mkdir out -Force | Out-Null
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$here = (Get-Location).Path; Set-Location .github\probe; '' | Set-Content result.txt -NoNewline
$server = Start-Process python 'threads-serve.py 8765' -PassThru -WindowStyle Hidden; Start-Sleep 2
"processors: $env:NUMBER_OF_PROCESSORS"
foreach ($page in 'soak.html?name=win', 'all.html?name=win', 'look.html?name=win', '?scale=0.3&name=win') {
    $before = (Get-Content result.txt | Measure-Object).Count
    & "$here\hemo.exe" --session beside --size 800x600 open "http://localhost:8765/$page" 2>&1 | Select-Object -First 3
    foreach ($i in 1..150) { if ((Get-Content result.txt | Measure-Object).Count -gt $before) { break }; Start-Sleep 1 }
    "=== $page after $i s"
    if ((Get-Content result.txt | Measure-Object).Count -gt $before) { Get-Content result.txt | Select-Object -Last 1 } else { & "$here\hemo.exe" --session beside snapshot 2>&1 | Select-Object -Last 40; & "$here\hemo.exe" --session beside console 2>&1 | Select-Object -Last 10 }
    Get-Process hemo -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Id): $([int]($_.PrivateMemorySize64 / 1MB)) MB private, $([int]($_.WorkingSet64 / 1MB)) MB there, $($_.Threads.Count) threads, $([int]$_.TotalProcessorTime.TotalMilliseconds) ms" }
    if ($page -like 'soak*') { Start-Sleep 12; 'twelve seconds later'; Get-Process hemo -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Id): $([int]($_.PrivateMemorySize64 / 1MB)) MB private, $([int]($_.WorkingSet64 / 1MB)) MB there, $($_.Threads.Count) threads" } }
}
& "$here\hemo.exe" --session beside quit 2>&1 | Select-Object -First 2
Copy-Item result.txt "$here\out\"; Stop-Process $server -Force; Set-Location $here; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
