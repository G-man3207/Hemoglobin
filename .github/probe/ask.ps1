# Somebody comes from Edge or Chrome: where do these keep bookmarks today, and does ours find them? A bookmark by Ctrl+D in each of them, the files in their profile, and then the menu of ours.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $site = '.github\probe\site'; mkdir $site -Force | Out-Null; 'one', 'two', 'three' | ForEach-Object { "<title>The page $_</title><h1>$_</h1>" | Set-Content "$site\$_.html" }; $server = Start-Process python "-m http.server 8765 --bind 127.0.0.1 --directory $site" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
foreach ($x in @('Edge', "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:LOCALAPPDATA\Microsoft\Edge\User Data", 'msedge'), @('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe', "$env:LOCALAPPDATA\Google\Chrome\User Data", 'chrome')) {
  $name, $exe, $data, $process = $x; "=== $name $((Get-Item $exe).VersionInfo.ProductVersion)"
  foreach ($page in 'one', 'two') { Start-Process $exe "--no-first-run --no-default-browser-check --disable-search-engine-choice-screen --start-maximized http://127.0.0.1:8765/$page.html"; Start-Sleep 6; foreach ($k in 'ctrl+d', 'enter') { try { [Hands]::Do(@('key', $k, 'wait', '1200')) } catch { "  $_" } }; [Hands]::Shot("$PWD\out\$name-$page.png") }
  # It writes them some seconds later, and at the end.
  Start-Sleep 5; Get-Process $process -ErrorAction SilentlyContinue | ForEach-Object { $null = $_.CloseMainWindow() }; Start-Sleep 4; Get-Process $process -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
  Get-ChildItem $data -Recurse -Depth 1 -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'ookmark|avorite' } | ForEach-Object { $b = [IO.File]::ReadAllBytes($_.FullName); "  $($_.FullName.Substring($data.Length)) $($_.Length) begins $([Text.Encoding]::ASCII.GetString($b, 0, [Math]::Min(24, $b.Length)) -replace '[^ -~]', '.'), has 'The page two': $([Text.Encoding]::UTF8.GetString($b).Contains('The page two'))" } }
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes; $root = [System.Windows.Automation.AutomationElement]::RootElement
function named($like) { $w = $root.FindFirst('Children', (New-Object System.Windows.Automation.PropertyCondition ([System.Windows.Automation.AutomationElement]::ClassNameProperty), 'Hemoglobin')); if ($w) { $w.FindAll('Descendants', [System.Windows.Automation.Condition]::TrueCondition) | Where-Object { try { $_.Current.Name -like $like } catch { $false } } | Select-Object -First 1 } }
function press($like) { foreach ($i in 1..20) { $e = named $like; if ($e) { try { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { "  $_" }; return "pressed '$($e.Current.Name)'" }; Start-Sleep -Milliseconds 300 }; "no '$like'" }
function round($what) { "=== ours, $what"; $was = $env:LOCALAPPDATA; Start-Process .\hemo.exe '--profile', "stars$(Get-Random)", 'http://127.0.0.1:8765/three.html'; Start-Sleep 7; [Hands]::Restore(); Start-Sleep 1
  foreach ($from in 'Edge', 'Chrome') { try { [Hands]::Do(@('key', 'ctrl+shift+o', 'wait', '2000')) } catch { "  $_" }; "  $(press 'Import')"; Start-Sleep 1; [Hands]::Shot("$PWD\out\$($what -replace '\W', '-')-$from-0.png"); "  $(press "From $from")"; Start-Sleep 2; [Hands]::Shot("$PWD\out\$($what -replace '\W', '-')-$from-1.png"); $n = foreach ($x in 'New bookmarks*', 'You have all*', 'There are no*', '*locks its*', 'The page two') { $e = named $x; if ($e) { $e.Current.Name } }; "  it says: $($n -join ' / ')"; try { [Hands]::Do(@('key', 'escape', 'wait', '500', 'key', 'escape', 'wait', '500')) } catch {} }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1 }
round 'as they are'
# Somebody who is signed in to Chrome, as far as its files go, and an Edge of the day when only the locked ones are left.
Move-Item "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Bookmarks" "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\AccountBookmarks" -Force; Remove-Item "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Bookmarks" -Force
round 'signed in, and locked'
Stop-Process $server -Force; exit 0
