# WHOSE WORD COUNTS FOR THE KIND OF A FILE ON WINDOWS (js, for 0.7.5): what the registry says of endings, what Chrome tells a website of chosen files with them,
# and the same again when the registry has a made-up kind for each: what Chrome repeats then is Windows' word, the rest is its own.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption)"
$root = [Microsoft.Win32.Registry]::ClassesRoot; $has = [ordered]@{}
foreach ($k in $root.GetSubKeyNames()) { if ($k.StartsWith('.')) { $v = $root.OpenSubKey($k).GetValue('Content Type'); if ($v) { $has[$k.ToLower()] = "$v" } } }
$has | ConvertTo-Json | Set-Content out\windows.json -Encoding ascii; "Windows has a kind for $($has.Count) endings"
node .github\probe\kinds.mjs out\windows.json out\as-is.json out\made-up.reg 2>&1 | ForEach-Object { "  $_" }
reg import out\made-up.reg 2>&1 | ForEach-Object { "$_" }
node .github\probe\kinds.mjs out\windows.json out\made-up.json 2>&1 | ForEach-Object { "  $_" }
exit 0
