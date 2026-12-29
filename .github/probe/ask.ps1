# Are the instructions for a person with a graphics card right (exp/tmp/win4-card.md)? They are done here word by word, with a build whose decoder works without one.
mkdir out, try, .github\probe\films -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
Get-ChildItem old -Recurse -File | Copy-Item -Destination .github\probe\films; $server = Start-Process python ".github\probe\films.py `"$PWD\out\seen.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
Expand-Archive (Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1).FullName try; Set-Location try
$text = Get-Content ..\.github\probe\card.md -Raw; $start = [regex]::Match($text, '(?m)\.\\hemo\.exe .*$').Value.Trim() -replace 'https://www.youtube.com', 'http://127.0.0.1:8767/tube.html?f=h264-60.mp4&rate=60&who=try'; $line = [regex]::Match($text, '(?m)^    (\$a = .*)$').Groups[1].Value.Trim()
"what they type: $start"; Invoke-Expression ($start -replace '(http\S+)', "'`$1'"); Start-Sleep 12; [Hands]::Shot("$PWD\..\out\1.png"); "the profiles: $((Get-ChildItem "$env:LOCALAPPDATA\Hemoglobin\Profiles" -ErrorAction SilentlyContinue).Name -join ', ')"; 'what the line says:'; Invoke-Expression $line | Out-String
Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | ForEach-Object { "  $($_.CommandLine)" }; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
