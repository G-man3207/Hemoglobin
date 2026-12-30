# ANOTHER PROGRAM ASKS FOR PAGES (hemo URL) while a hand uses the window and page processes are killed: which pages does the server never hear of? $env:ONLY: 'SEED SECONDS KILLS', such as '1 600 0.2'. The build in next/.
$env:ONLY = '3 600 0.2'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(.\hemo.exe --version)"
$more = if ($env:ONLY) { $env:ONLY } else { '1 600 0.2' }; $python = Start-Process python "-u .github\probe\asks.py `"$PWD\hemo.exe`" $more" -NoNewWindow -PassThru; $null = $python.Handle; if (-not $python.WaitForExit(740000)) { 'STOPPED AFTER TWELVE MINUTES'; taskkill /T /F /PID $python.Id | Out-Null }
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; exit 0
