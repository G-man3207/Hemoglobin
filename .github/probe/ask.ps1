# BACK AFTER SIGNING OUT (backout.py): old/ and next/.
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; $all = @()
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "${x}: $(& "p-$x\hemo.exe" --version)"; $all += "$x=$PWD\p-$x\hemo.exe" } }
python -u .github\probe\backout.py @all; exit 0
