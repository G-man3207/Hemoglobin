# A film in a layer of its own below the window (user32/film.blood), in the real browser: colours, what lies over it, scrolling, the whole screen, the small window, tabs, two windows, a busy page, and what is left at the end.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\look.cs
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $n = 0; function shot($what) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$what.png") }
$server = Start-Process python ".github\probe\films.py `"$PWD\out\seen.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; & .\hemo.exe --version
function desk { $p = Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object CommandLine -match '--user32' | Select-Object -First 1; $q = Get-Process -Id $p.ProcessId; "$([int]($q.PrivateMemorySize64 / 1MB)) MB, $($q.HandleCount) handles, $($q.Threads.Count) threads, the card is $(if (($q.Modules | Where-Object ModuleName -match '^d3d11.dll$')) { 'there' } else { 'not there' })$(foreach ($c in Get-CimInstance Win32_Process -Filter "Name='hemo.exe'" | Where-Object CommandLine -match '--films') { $r = Get-Process -Id $c.ProcessId -ErrorAction SilentlyContinue; ", films by a process of $([int]($r.PrivateMemorySize64 / 1MB)) MB, $([Math]::Round($r.CPU, 2)) s so far" })" }
$url = 'http://127.0.0.1:8767/under.html'
Start-Process .\hemo.exe 'about:blank'; Start-Sleep 4; $w = [Look]::All()[0]; [Look]::MoveWindow($w, 10, 10, 960, 700, $true) | Out-Null; [Look]::SetForegroundWindow($w) | Out-Null; hands wait 1000
"before: $(desk)"
hands key ctrl+l wait 300 type $url key enter wait 3500; $t = [Hands]::Title(); $line = [Look]::Green($w, 700); "the page: $t, its line at $line; $(desk)"; shot 'window'
"colours: $([Look]::Colours($w, 50, 800, $line + 100))"
"it moves: $([Look]::Moves($w, 50, $line + 340, 800, 40, 3000))"
hands move 300 400 wait 900; shot 'controls'; hands move 300 200 wait 200 key o wait 700; shot 'over'; hands key o wait 300 move 900 240 wait 3500
[Look]::Watch($w, 580, 450); foreach ($i in 1..5) { hands wheel 0 -120 wait 400; hands wheel 0 120 wait 400 }; foreach ($i in 1..5) { hands wheel 0 -120 wait 60 wheel 0 120 wait 60 }; foreach ($i in 1..4) { hands key down wait 150 }; foreach ($i in 1..4) { hands key up wait 150 }; hands wait 800; "by the wheel: $([Look]::Stop())"; shot 'scrolled'
[Look]::Watch($w, 580, 450); foreach ($i in 1..12) { [Look]::MoveWindow($w, 10, 10, 960 + 5 * $i, 700 - 4 * $i, $true) | Out-Null; Start-Sleep -Milliseconds 60 }; foreach ($i in 11..0) { [Look]::MoveWindow($w, 10, 10, 960 + 5 * $i, 700 - 4 * $i, $true) | Out-Null; Start-Sleep -Milliseconds 60 }; hands wait 600; "pulled smaller and larger: $([Look]::Stop())"; shot 'resized'
hands key ctrl+'#BB' wait 900; shot 'larger'; hands key ctrl+0 wait 900; $line = [Look]::Green($w, 700); "back at 100%: line at $line, $([Look]::Colours($w, 50, 800, $line + 100))"
hands key b wait 300; "while the page is busy: $([Look]::Moves($w, 50, $line + 340, 800, 40, 1600))"; hands wait 1500
hands click 925 54 wait 900; shot 'menu'; hands key escape wait 400
hands key f wait 1800; "whole screen: $([Hands]::Title()), $([Look]::Colours($w, 0, 1024, 300))"; shot 'whole'; hands key escape wait 1200; $line = [Look]::Green($w, 700); "back in the window: line at $line, $([Look]::Colours($w, 50, 800, $line + 100))"; shot 'back'
hands key ctrl+t wait 1200; shot 'tab'; $line2 = [Look]::Green($w, 700); "another tab: the line is at $line2; $(desk)"; hands key ctrl+w wait 1500; "the tab again: $([Look]::Colours($w, 50, 800, $line + 100))"
hands key p wait 2500; "small window: $([Hands]::Title()), windows $([Look]::All().Count)"; shot 'small'; $small = [Look]::All() | Where-Object { $_ -ne $w } | Select-Object -First 1; if ($small) { "in there: $([Look]::Moves($small, 0, 160, 380, 40, 1500))" }
[Look]::SetForegroundWindow($w) | Out-Null; hands wait 400 key f5 wait 3500; "after a reload: windows $([Look]::All().Count), $([Look]::Colours($w, 50, 800, $line + 100))"
hands key ctrl+n wait 2500 type $url key enter wait 3500; $all = [Look]::All(); "two windows: $($all.Count)"; [Look]::MoveWindow($all[0], 60, 60, 960, 700, $true) | Out-Null; hands wait 1500; shot 'two'; "the one in front: $([Look]::Colours($all[0], 50, 800, $line + 100)); $(desk)"; hands key ctrl+shift+w wait 1500; "one again: $([Look]::All().Count)"
[Look]::SetForegroundWindow($w) | Out-Null; hands wait 400 click 500 200 wait 400; "put away and back: $([Look]::ShowWindow($w, 6) | Out-Null; Start-Sleep 1; [Look]::ShowWindow($w, 9) | Out-Null; [Look]::SetForegroundWindow($w) | Out-Null; Start-Sleep 2; $l = [Look]::Green($w, 700); "line at $l, $([Look]::Colours($w, 50, 800, $l + 100))")"; shot 'restored'
hands click 500 200 wait 300 key ctrl+l wait 300 type 'about:blank' key enter wait 1500; shot 'gone'; "gone: $(desk)"; Start-Sleep 11; "11 s later: $(desk)"
hands key ctrl+l wait 300 type $url key enter wait 3500; $l = [Look]::Green($w, 700); "again: line at $l, $([Look]::Colours($w, 50, 800, $l + 100)); $(desk)"; shot 'again'
# Whoever puts all windows together ends, as with a new driver: what was with it is gone.
$d = (Get-Process dwm | Select-Object -First 1).Id; taskkill /f /pid $d 2>&1 | Out-Null; Start-Sleep 5; "the desktop began anew ($d, now $((Get-Process dwm -ErrorAction SilentlyContinue | Select-Object -First 1).Id)): $([Look]::Colours($w, 50, 800, $l + 100)); $([Look]::Moves($w, 50, $l + 340, 800, 40, 2000)); $(desk)"; shot 'new-desktop'
[Look]::SetForegroundWindow($w) | Out-Null; hands click 500 200 wait 300
# Only a build that shall say so writes that.
if (Test-Path C:\Users\Public\hemo-card.txt) { "the card: $((Get-Content C:\Users\Public\hemo-card.txt) -join '; ')" }
$last = Get-Process hemo | Measure-Object; hands key alt+f4 wait 3000; "left at the end: $(@(Get-Process hemo -ErrorAction SilentlyContinue).Count) of $($last.Count)"
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server -Force; exit 0
