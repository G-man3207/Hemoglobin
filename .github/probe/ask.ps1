# Whether two browsers ever have the same profile: many starts at once, one that hangs, one that ends, one that crashed (hold.py). By fresh.
mkdir out -Force | Out-Null
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe } else { Get-ChildItem next -Recurse -Filter hemo.exe | Select-Object -First 1 | Copy-Item -Destination hemo.exe }
python .github\probe\hold.py .\hemo.exe 2>&1 | Tee-Object out\hold.txt
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
