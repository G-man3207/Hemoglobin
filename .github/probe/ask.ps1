# Which face of a family each weight gives: widths and ink of a line in Edge, Chrome and ours (weights.html). By fresh.
mkdir out -Force | Out-Null
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
foreach ($b in @('edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'), @('chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe')) { Start-Process $b[1] "--user-data-dir=$env:TEMP\fw-$($b[0])", '--no-first-run', '--no-default-browser-check', "http://127.0.0.1:8765/weights.html?$($b[0])"; Start-Sleep 22; Get-Process msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; Start-Process "$PWD\hemo.exe" 'http://127.0.0.1:8765/weights.html?ours'; Start-Sleep 40; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force }
Get-Content $log -Encoding utf8 | ForEach-Object { $_.Substring(0, [Math]::Min(700, $_.Length)) }
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
