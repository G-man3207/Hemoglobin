# How long short waits take, by when a thread asks for the fine clock: ticks.c.
mkdir out -Force | Out-Null
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\ticks.c /Feticks.exe" | Out-Null
.\ticks.exe
exit 0
