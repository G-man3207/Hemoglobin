# WHAT CAME INTO 0.11 ON THE MORNING OF 2 JANUARY AND CAN DIFFER ON WINDOWS (new11b.py): next/, old/ (the public version before) and Chrome. ONLY: some of 'day area three'.
$env:ONLY = 'area'
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; $all = @()
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "${x}: $(& "p-$x\hemo.exe" --version)"; $all += "$x=$PWD\p-$x\hemo.exe" } }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; "Chrome $((Get-Item $chrome).VersionInfo.ProductVersion)"; $all += "chrome=$chrome"
python -u .github\probe\new11b.py @all; exit 0
