# How wide letters are in fonts of Windows at each size, in Edge at 100 and 125 % and in ours (px-widths.html): where a line isn't as long as its font says
mkdir out -Force | Out-Null
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"
foreach ($k in 1, 1.25) { Start-Process $edge "--user-data-dir=$env:TEMP\px-w$k --no-first-run --no-default-browser-check --force-device-scale-factor=$k http://127.0.0.1:8765/px-widths.html?$k"; Start-Sleep 25; Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; Start-Process "$PWD\hemo.exe" 'http://127.0.0.1:8765/px-widths.html'; Start-Sleep 30; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force }
Get-Content $log -Encoding utf8
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
