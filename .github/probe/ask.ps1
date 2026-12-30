# WHAT UI AUTOMATION SAYS OF FIELDS, in ours and in Chrome (typed.html): role, properties, patterns, values, and the events between the steps. The build in next/.
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out -Force | Out-Null
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)"
python -m pip install --quiet comtypes 2>&1 | Select-Object -Last 1
python -u .github\probe\uia.py ours "$PWD\hemo.exe"
Start-Sleep 2; $chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe'; "Chrome $((Get-Item $chrome).VersionInfo.ProductVersion)"
python -u .github\probe\uia.py Chrome $chrome "--user-data-dir=$env:TEMP\c1" --no-first-run --no-default-browser-check --force-renderer-accessibility
exit 0
