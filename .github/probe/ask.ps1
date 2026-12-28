# What games hear of the mouse at 100, 125 and 150 %, ours beside Edge: movementX and movementY while the pointer is locked, and without.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8; $server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
foreach ($k in 0, 1, 2) { [Hands]::Scale($k); Start-Sleep 3
  foreach ($who in 'ours', 'edge') { $url = "http://127.0.0.1:8765/steps.html?who=$who"
    if ($who -eq 'ours') { Start-Process .\hemo.exe $url } else { Start-Process $edge "--user-data-dir=$env:TEMP\steps", '--no-first-run', '--no-default-browser-check', $url }; Start-Sleep 6
    hands click 300 400 wait 1500 by 30 10 wait 60 by -5 7 wait 60; foreach ($i in 1..9) { hands by 1 0 wait 40 }; hands wait 300 type s wait 500 key escape wait 700 type s wait 300 move 300 400 wait 100 move 301 400 wait 60 move 302 400 wait 60 move 303 400 wait 60 move 310 400 wait 300 type f wait 700
    [Hands]::Shot("$PWD\out\$who-$k.png"); Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 } }
Get-Content $log | Where-Object { $_ -match '^### (ours|edge)' }
Stop-Process $server -Force; exit 0
