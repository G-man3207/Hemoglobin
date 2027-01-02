# WHEN DOES THE MENU OF THE RIGHT BUTTON COME, AND WHAT DOES THE PAGE HEAR (rightmenu.py, for win-mouse): Chrome, Edge, next/ and old/ if there. ONLY=words: only cases with one of these in their name.
$env:ONLY = 'ourmenus'
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null; "$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2; $all = @()
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; "${x}: $(& "p-$x\hemo.exe" --version)"; $all += "$x=$PWD\p-$x\hemo.exe" } }
$chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; "Chrome $((Get-Item $chrome).VersionInfo.ProductVersion)"; $all += "chrome=$chrome"
$edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"; "Edge $((Get-Item $edge).VersionInfo.ProductVersion)"; $all = @("chrome=$chrome", "edge=$edge") + @($all | Where-Object { $_ -notmatch "^chrome=" })
if ($env:ONLY -match "ourmenus") { python -u .github\probe\ourmenus.py @all } else { python -u .github\probe\rightmenu.py @all }; exit 0
