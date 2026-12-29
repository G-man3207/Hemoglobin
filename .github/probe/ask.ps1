# Which kind of film does YouTube send us, by its own words, at the quality that it chooses and at 1080p? What does it ask before that? With what we answer today, and with what a browser would say whose chip knows VP9, or H.264.
mkdir out, plug -Force | Out-Null; $zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; Copy-Item .github\probe\plugin.json, .github\probe\page.js plug
"$(.\hemo.exe --version), $((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS"; $look = Get-Content .github\probe\look.js -Raw
foreach ($as in 'today', 'vp0?9', 'avc1') { if ($as -ne 'today') { "window.__films = '$as'`n" + (Get-Content .github\probe\page.js -Raw) | Set-Content plug\page.js -Encoding utf8 }; $s = "y$(Get-Random)"; "=== $as"
  foreach ($id in 'aqz-KE-bpKQ', 'LXb3EKWsInQ') { $null = .\hemo.exe --session $s --size 1920x1080 --plugin "$PWD\plug" open "https://www.youtube.com/watch?v=$id" 2>&1; $null = .\hemo.exe --session $s wait 9000; "  $id, by itself: $(.\hemo.exe --session $s eval $look)"
    $null = .\hemo.exe --session $s eval "(() => { const p = document.querySelector('#movie_player'); p?.setPlaybackQualityRange?.('hd1080', 'hd1080'); p?.playVideo?.(); return 1 })()"; $null = .\hemo.exe --session $s wait 9000; "  $id, 1080p: $(.\hemo.exe --session $s eval $look)"
    if ($id -eq 'aqz-KE-bpKQ') { $null = .\hemo.exe --session $s screenshot "$PWD\out\$($as -replace '\W').png"; "  it asked: $(.\hemo.exe --session $s eval 'JSON.stringify(window.__asked, null, 1)')" } }
  .\hemo.exe --session $s quit }
exit 0
