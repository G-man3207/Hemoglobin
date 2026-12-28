# Whether a website gives Edge the same as ours once Edge has our name (User-Agent), and what Best Buy says to ours without its blocker. By fresh.
mkdir out -Force | Out-Null
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8'
$ours = (.\hemo.exe --session ua eval 'navigator.userAgent' 2>&1 | Select-Object -First 1) -replace '"'; "ours says: $ours"
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'; $plain = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0'
foreach ($k in 1, 2) { foreach ($x in @('plain', $plain), @('ours', $ours)) { foreach ($s in @('nasa', 'https://www.facebook.com/NASA'), @('natgeo', 'https://www.facebook.com/natgeo')) {
  $f = "$PWD\out\$($s[0])-$($x[0])-$k"; $p = Start-Process $edge "--headless=new", "--user-data-dir=$env:TEMP\n2-$($x[0])-$k-$($s[0])", '--no-first-run', "--user-agent=`"$($x[1])`"", '--window-size=1500,1000', '--timeout=14000', "--screenshot=$f.png", $s[1] -PassThru; $p.WaitForExit(40000) | Out-Null
  $p = Start-Process $edge "--headless=new", "--user-data-dir=$env:TEMP\n2-$($x[0])-$k-$($s[0])", '--no-first-run', "--user-agent=`"$($x[1])`"", '--window-size=1500,1000', '--timeout=14000', '--dump-dom', $s[1] -PassThru -RedirectStandardOutput "$f.html"; $p.WaitForExit(40000) | Out-Null
  $t = Get-Content "$f.html" -Raw -ErrorAction SilentlyContinue; "Edge as $($x[0]), $($s[0]), turn $k`: $([int]($t.Length / 1000)) kB, says 'isn't available': $($t -match 'available right now'), has Intro: $($t -match '>Intro<')"; Remove-Item "$f.html" -ErrorAction SilentlyContinue
} } }
.\hemo.exe --session bb --size 1912x950 open https://www.bestbuy.com/ 2>&1 | Out-File out\bb-open.txt; Start-Sleep 6
foreach ($i in 1..4) { .\hemo.exe --session bb scroll down 900 2>&1 | Out-Null; Start-Sleep 2 }
"Best Buy: $(.\hemo.exe --session bb eval '[(document.body.innerText.match(/Oops! Something went wrong/g) || []).length, document.body.innerText.length].join()' 2>&1 | Select-Object -First 1)"
.\hemo.exe --session bb screenshot "$PWD\out\bb.png" 2>&1 | Out-Null; .\hemo.exe --session bb console 5000 2>&1 | Out-File out\bb-console.txt; .\hemo.exe --session bb network all 2>&1 | Out-File out\bb-network.txt
.\hemo.exe quit 2>&1 | Out-Null; Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
