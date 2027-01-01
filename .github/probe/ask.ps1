# How high the box of each letter in a formula is (px-mathrows.html), in Edge at 100, 125 and 150 % and in ours at 100 %. tools/px-page/mr.py compares two such lists.
mkdir out -Force | Out-Null
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"
foreach ($k in 1, 1.25, 1.5) { Start-Process $edge "--user-data-dir=$env:TEMP\px-m$k --no-first-run --no-default-browser-check --force-device-scale-factor=$k http://127.0.0.1:8765/px-mathrows.html?$k"; Start-Sleep 20; Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; Start-Process "$PWD\hemo.exe" 'http://127.0.0.1:8765/px-mathrows.html'; Start-Sleep 25; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force }
"lines: $((Get-Content $log -Encoding utf8).Count)"
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
