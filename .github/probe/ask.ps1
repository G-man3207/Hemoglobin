# How many pictures a second something that moves gets, and how even the times are that the page is told: frames.html in ours (next/) and in Chrome, small and over the whole page. The screen has 64 a second.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
foreach ($round in 1..2) { foreach ($kind in 'small', 'big') { foreach ($who in $(if ($env:ONLY -eq 'ours') { @('ours') } else { 'ours', 'chrome' })) {
  $url = "http://127.0.0.1:8765/frames.html?$kind&every=15.625"; $dir = "$env:TEMP\frames-$(Get-Random)"; $had = @(Get-Content $log).Count
  if ($who -eq 'ours') { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = $dir; mkdir $dir | Out-Null; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was } else { Start-Process $chrome "--user-data-dir=$dir", '--no-first-run', '--no-default-browser-check', '--disable-search-engine-choice-screen', '--window-size=1000,740', $url }
  foreach ($i in 1..60) { Start-Sleep -Milliseconds 500; if (@(Get-Content $log).Count -gt $had) { break } }
  "$who, $kind`: $(@(Get-Content $log | Where-Object { $_ -and $_ -notmatch '^###' })[-1])"
  Get-Process hemo, chrome -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
} } }
Stop-Process $server -Force; exit 0
