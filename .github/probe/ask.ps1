# Addresses that a further start of ours brings: how many are lost on a busy computer, and whether a start becomes a browser of its own (busy.py). By fresh.
mkdir out -Force | Out-Null
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
python .github\probe\busy.py 2>&1 | Tee-Object out\busy.txt
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
