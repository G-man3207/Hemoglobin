# Fonts of Windows with axes, in Edge and in ours (px-segvar.html), with a picture of both
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
function picture($file) { $b = New-Object System.Drawing.Bitmap 1024, 768; $g = [System.Drawing.Graphics]::FromImage($b); $g.CopyFromScreen(0, 0, 0, 0, $b.Size); $b.Save("$PWD\out\$file.png", [System.Drawing.Imaging.ImageFormat]::Png); $g.Dispose(); $b.Dispose() }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"
foreach ($k in ,1) { Start-Process $edge "--user-data-dir=$env:TEMP\px-s$k --no-first-run --no-default-browser-check --force-device-scale-factor=$k http://127.0.0.1:8765/px-segvar.html?$k"; Start-Sleep 12; picture edge; Get-Process msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; Start-Process "$PWD\hemo.exe" 'http://127.0.0.1:8765/px-segvar.html'; Start-Sleep 12; picture ours; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force }
if ($zip) { $h = "$PWD\hemo.exe"; & $h --session a open http://127.0.0.1:8765/px-segvar.html; Start-Sleep 6; & $h --session a console; & $h --session a network | Select-Object -Last 12; & $h --session a eval "getComputedStyle(document.querySelector('span')).fontFamily"; & $h --session a quit }
Get-Content $log -Encoding utf8
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
