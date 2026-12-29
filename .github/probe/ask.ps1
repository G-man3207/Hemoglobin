# An emoji that a page draws for the first time, on canvases, in SVG pictures, textures and workers (px-emoji-use.html, by pixels): how many points are there AT ONCE, in the released build (old/) and the new one (next/)? Nothing may be 0.
mkdir out, one, two -Force | Out-Null
foreach ($x in @('old', 'one'), @('next', 'two')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C $x[1] hemo.exe; "$($x[1]) ($($x[0])/): $(& ".\$($x[1])\hemo.exe" --version)" } }
$log = "$PWD\out\said.txt"; '' | Set-Content $log; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 3
foreach ($x in 'one', 'two') { if (!(Test-Path ".\$x\hemo.exe")) { continue }; $env:LOCALAPPDATA = "$env:TEMP\use-$x"; mkdir $env:LOCALAPPDATA -Force | Out-Null; $line = @()
    foreach ($s in 'text', 'image', 'pattern', 'bitmap', 'blob', 'foreign', 'gl', 'worker', 'gradient', 'paint', 'stroke', 'shadow', 'metrics') { $got = foreach ($has in '', '&has') { $said = & ".\$x\hemo.exe" --session "u$x" --once open "http://127.0.0.1:8765/px-emoji-use.html?$s$has" then eval 'new Promise(r=>{const t=setInterval(()=>{if(window.done!==undefined){clearInterval(t);r(String(window.done))}},20);setTimeout(()=>r(`nothing`),9000)})' 2>&1 | Out-String; ($said.Trim() -split "`n")[-1].Trim() }; $line += "$s $($got -join ' ')" }
    "$x`: $($line -join ' | ')" }
Stop-Process $server -Force; exit 0
