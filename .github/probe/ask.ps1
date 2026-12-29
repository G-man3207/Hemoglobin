# What the calls of Windows cost that the process with our windows makes for each key and each picture: calls.c.
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\calls.c /Fecalls.exe" | Select-String 'error'
"$((Get-CimInstance Win32_OperatingSystem).Caption), $((Get-CimInstance Win32_Processor | Select-Object -First 1).Name)"; foreach ($i in 1..2) { "--- round $i, in microseconds"; & .\calls.exe }
exit 0
