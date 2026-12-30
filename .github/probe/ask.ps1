# Jobs of Blood's pool that sleep in a call which Blood doesn't know of (driver, issue 48): main.blood is the whole program. It has nothing of the browser in it.
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Force out, "$env:RUNNER_TEMP\naps" | Out-Null
Copy-Item .github\probe\*.blood "$env:RUNNER_TEMP\naps"
$env:GITHUB_PATH = "$env:RUNNER_TEMP\path.txt"
& 'C:\Program Files\Git\bin\sh.exe' .github/blood.sh 2>&1 | ForEach-Object { "$_" }
$env:PATH = (Get-Content $env:GITHUB_PATH -Raw).Trim() + ';' + $env:PATH
Set-Location "$env:RUNNER_TEMP\naps"
$env:BLOOD_CACHE_DIR = "$env:RUNNER_TEMP\naps-cache"
cmd /c "blood build naps.main -o naps.exe 2>&1" | Select-Object -Last 20
$said = "$env:GITHUB_WORKSPACE\out\naps.txt"
"$((Get-CimInstance Win32_OperatingSystem).Caption) $((Get-CimInstance Win32_OperatingSystem).BuildNumber), $env:NUMBER_OF_PROCESSORS processors" | Tee-Object $said
foreach ($k in 1..2) { cmd /c "naps.exe 2>&1" | Tee-Object -Append $said }
