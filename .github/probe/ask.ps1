# Chinese, Japanese and Korean in two builds: old/ and next/ (OLD=RUN2 win-probe.sh cjk RUN). See cjk.py.
mkdir out -Force | Out-Null
foreach ($x in @('old', 'old'), @('next', 'new')) { $zip = Get-ChildItem $x[0] -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir t -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C t hemo.exe; Move-Item t\hemo.exe "$($x[1]).exe" -Force; "$($x[1]): $(& ".\$($x[1]).exe" --version)" }
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
"fonts: $((Get-ChildItem C:\Windows\Fonts | Where-Object Name -Match 'msyh|msjh|YuGoth|malgun|meiryo|msgothic|simsun|mingliu|batang' | ForEach-Object { "$($_.Name) $([int]($_.Length / 1MB)) MB" }) -join ', ')"
python -m pip install -q pillow numpy 2>&1 | Select-Object -Last 1
python .github\probe\cjk.py 2>&1 | ForEach-Object { "$_" }
exit 0
