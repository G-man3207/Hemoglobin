# Whether an address that a second start of ours brings always becomes a tab, also right after another tab was closed. By fresh.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
"what the server says"; .\hemo.exe --session ps open https://www.playstation.com/en-us/ 2>&1 | Select-Object -First 4; .\hemo.exe --session ps network all 2>&1 | Select-Object -First 4; .\hemo.exe --session ps close 2>&1 | Out-Null
Start-Process .\hemo.exe 'about:blank'; Start-Sleep 6; "first: $([Hands]::Title())"; $lost = 0; $all = 0
foreach ($wait in 0, 200, 900, 1500) { foreach ($u in 'https://www.playstation.com/en-us/', 'https://example.com/', 'https://store.epicgames.com/en-US/', 'https://www.playstation.com/en-us/', 'https://example.org/', 'https://www.nytimes.com/games/wordle/index.html', 'https://www.playstation.com/en-us/', 'https://example.net/') {
  $t = Get-Date; $p = Start-Process .\hemo.exe $u -PassThru; $p.WaitForExit(9000) | Out-Null; $ms = [int]((Get-Date) - $t).TotalMilliseconds; Start-Sleep 5; $title = [Hands]::Title(); $all++; $bad = $title -match '^(New tab|Hemoglobin|about:blank)' -or -not $title; if ($bad) { $lost++; [Hands]::Shot("$PWD\out\lost-$all.png") }
  "$wait ms after the last: $u -> '$title' (handed over in $ms ms, exit $($p.ExitCode))$(if ($bad) { ' LOST' })"
  if (-not $bad) { try { [Hands]::Do(@('key', 'ctrl+w', 'wait', "$wait")) } catch { "  $_" } }
} }
"$lost of $all lost"; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
