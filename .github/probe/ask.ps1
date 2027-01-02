# WHO LISTENS OVER UI AUTOMATION, AND FROM WHEN ON (uiafocus.py): old/ (public), next/ and Chrome. ONLY='8': so often each. ONLY='25f': each time by a program of its own, which begins to listen before the start and in the same moment.
$env:ONLY = '25f'
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; $all = @()
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "${x}: $(& "p-$x\hemo.exe" --version)"; $all += "$x=$PWD\p-$x\hemo.exe" } }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; if (Test-Path $chrome) { $all += "Chrome=$chrome" }
python -m pip install --quiet comtypes 2>&1 | Select-Object -Last 1
$times = if ($env:ONLY -match '^(\d+f?)') { $Matches[1] } else { 8 }; python -u .github\probe\uiafocus.py $times @all; exit 0
