# Which of the locks of a page process kill it: locks.c, on Windows 11 for ARM (ON=windows-11-arm) as a program for Intel and as one for ARM, elsewhere for Intel.
$os = Get-CimInstance Win32_OperatingSystem; "$($os.Caption) $($os.Version), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
foreach ($for in $(if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64_amd64', 'arm64' } else { 'amd64' })) {
  cmd /c "`"$vs\VC\Auxiliary\Build\vcvarsall.bat`" $for >nul && cl /nologo /O2 /guard:cf .\.github\probe\locks.c /Felocks-$for.exe /link /guard:cf /DYNAMICBASE /HIGHENTROPYVA" | Select-String 'error|warning'; "=== $for"; & ".\locks-$for.exe" }
Get-WinEvent -FilterHashtable @{ LogName = 'Application'; ProviderName = 'Application Error', 'Windows Error Reporting' } -MaxEvents 6 -ErrorAction SilentlyContinue | ForEach-Object { ($_.Message -split "`n" | Select-Object -First 9) -join ' | ' }
exit 0
