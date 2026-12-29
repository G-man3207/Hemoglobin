# What does it cost to give memory back to Windows? discard.c: rows of a large list, in several ways.
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\discard.c /Fediscard.exe" | Select-String 'error'
& .\discard.exe
exit 0
