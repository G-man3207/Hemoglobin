# What Facebook's page of a profile says and asks for in ours, without a window: what the console has, all requests, a picture. By fresh.
mkdir out -Force | Out-Null
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$PSDefaultParameterValues['Out-File:Encoding'] = 'utf8'
foreach ($x in @('nasa', 'https://www.facebook.com/NASA'), @('natgeo', 'https://www.facebook.com/natgeo'), @('insta', 'https://www.instagram.com/nasa/'), @('kayak', 'https://www.kayak.com/')) {
  $n = $x[0]; "=== $n"; .\hemo.exe --session "s$n" --size 1500x900 open $x[1] 2>&1 | Out-File "out\$n-open.txt"; Start-Sleep 9
  .\hemo.exe --session "s$n" eval 'document.body.innerText.slice(0, 1500)' 2>&1 | Out-File "out\$n-text.txt"; .\hemo.exe --session "s$n" screenshot "$PWD\out\$n.png" 2>&1 | Out-Null
  .\hemo.exe --session "s$n" console 5000 2>&1 | Out-File "out\$n-console.txt"; .\hemo.exe --session "s$n" network all 2>&1 | Out-File "out\$n-network.txt"; Get-Content "out\$n-text.txt" | Select-Object -First 3 | ForEach-Object { $_.Substring(0, [Math]::Min(400, $_.Length)) }
  .\hemo.exe --session "s$n" close 2>&1 | Out-Null
}
.\hemo.exe quit 2>&1 | Out-Null; Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
