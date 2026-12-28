# Facebook's profile in ours and in Edge: which data came with the page, and the code that says "Action bar is null on Comet". By fresh.
mkdir out -Force | Out-Null
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
foreach ($x in @('nasa', 'https://www.facebook.com/NASA'), @('natgeo', 'https://www.facebook.com/natgeo')) {
  python .github\probe\ours.py $x[1] "out\$($x[0])-ours.json" "f$($x[0])"; python .github\probe\edge.py $x[1] "out\$($x[0])-edge.json"
  "$($x[0]): ours $((Get-Item "out\$($x[0])-ours.json" -ErrorAction SilentlyContinue).Length), Edge $((Get-Item "out\$($x[0])-edge.json" -ErrorAction SilentlyContinue).Length)"
}
Get-Process hemo, msedge -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
