# A bad day for a profile, on Windows: it lies on a small disk that runs full. Does the browser still start, what does it say when one bookmarks a page or downloads something, and is all of before still there once there is room again? Then it is killed again and again right after a bookmark was made.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $site = "$PWD\.github\probe\site"; mkdir $site -Force | Out-Null; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
foreach ($x in 'one', 'two', 'three') { "<title>The page $x</title><h1>$x</h1><a href=file.bin download style='position:fixed;left:0;top:50%;width:100%;height:40%;background:#cde'>a file</a>" | Set-Content "$site\$x.html" }; $b = New-Object byte[] 3000000; (New-Object Random 5).NextBytes($b); [IO.File]::WriteAllBytes("$site\file.bin", $b)
foreach ($k in 1..12) { "<title>Kill $k</title><h1>$k</h1>" | Set-Content "$site\kill$k.html" }
$server = Start-Process python "-m http.server 8765 --bind 127.0.0.1 --directory `"$site`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version); $((Get-CimInstance Win32_OperatingSystem).Caption)"
"create vdisk file=C:\V.vhd maximum=120 type=expandable`nselect vdisk file=C:\V.vhd`nattach vdisk`ncreate partition primary`nformat fs=ntfs quick label=V`nassign letter=V" | Set-Content dp.txt -Encoding ascii; $null = diskpart /s dp.txt
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'; $name = '{374DE290-123F-4565-9164-39C4925E467B}'; mkdir V:\d, V:\p -Force | Out-Null; Set-ItemProperty $key $name 'V:\d' -Type ExpandString
$A = [System.Windows.Automation.AutomationElement]; $T = [System.Windows.Automation.ControlType]
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function window { foreach ($w in $A::RootElement.FindAll('Children', [System.Windows.Automation.PropertyCondition]::new($A::ClassNameProperty, 'Hemoglobin'))) { if ($w.Current.Name) { return $w } } }
function start_ours($url) { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = 'V:\p'; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was; foreach ($i in 1..60) { Start-Sleep -Milliseconds 250; if (window) { break } }; Start-Sleep 3; if (window) { [Hands]::Restore() } else { '  NO WINDOW' } }
function names($what) { $w = window; if ($w) { @($w.FindAll('Descendants', [System.Windows.Automation.Condition]::TrueCondition) | ForEach-Object { try { $_.Current.Name } catch { } } | Where-Object { $_ -match $what } | Select-Object -Unique) -join ' / ' } else { 'no window' } }
function marks { hands key ctrl+shift+o wait 1500; "  bookmarks: $(names '^(The page|Kill)')"; [Hands]::Shot("$PWD\out\marks-$($script:n).png"); $script:n++; hands key escape wait 300 }
function free { "$([int]((Get-Volume -DriveLetter V).SizeRemaining / 1KB)) KB free" }
$n = 0; "=== room enough, $(free)"; start_ours 'http://127.0.0.1:8765/one.html'; hands key ctrl+d wait 800 key enter wait 1500; marks; hands key alt+f4 wait 3000; "  files: $((Get-ChildItem V:\p -Recurse -File | Where-Object Length -gt 0).Count), $(free)"
$left = (Get-Volume -DriveLetter V).SizeRemaining; $null = fsutil file createnew V:\fill ([int64]($left - 200KB)); foreach ($k in 1..40) { try { [IO.File]::WriteAllBytes("V:\fill$k", (New-Object byte[] 8192)) } catch { break } }
"=== THE DISK IS FULL, $(free)"; start_ours 'http://127.0.0.1:8765/two.html'; "  title: $([Hands]::Title())"; hands key ctrl+d wait 1500; [Hands]::Shot("$PWD\out\full-1.png"); "  after Ctrl+D it says: $(names 'disk|full|saved|save|room|space|could not|bookmark')"; hands key enter wait 1500; marks
hands click 500 450 wait 3000; [Hands]::Shot("$PWD\out\full-2.png"); "  after a download it says: $(names 'disk|full|saved|failed|room|space|could not')"; "  downloads: $((Get-ChildItem V:\d | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')"; hands key alt+f4 wait 3000; "  still running: $(@(Get-Process hemo -ErrorAction SilentlyContinue).Count)"; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
Remove-Item V:\fill*; "=== room again, $(free)"; start_ours 'http://127.0.0.1:8765/three.html'; "  title: $([Hands]::Title())"; marks; hands click 500 450 wait 3000; "  downloads: $((Get-ChildItem V:\d | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', ')"; hands key alt+f4 wait 3000
'=== killed right after each bookmark'; $r = New-Object Random 3; $wrong = 0
foreach ($k in 1..12) { start_ours "http://127.0.0.1:8765/kill$k.html"; $ms = $r.Next(0, 400); hands key ctrl+d wait 500 key enter; Start-Sleep -Milliseconds $ms; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep -Milliseconds 700 }
start_ours 'http://127.0.0.1:8765/three.html'; marks; hands key alt+f4 wait 2000; Stop-Process $server -Force; exit 0
