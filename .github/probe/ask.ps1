# Whether Microsoft's decoder and Direct3D work in a process that is locked in: jail.c.
mkdir out -Force | Out-Null
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 /MT .\.github\probe\jail.c /Fejail.exe" | Select-String 'error|warning C4[0-6]' | Select-Object -First 12
curl.exe -sfL -m 120 -o h264.mp4 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/1080/Big_Buck_Bunny_1080_10s_5MB.mp4'
# A container may only read what is allowed to it.
mkdir C:\jail -Force | Out-Null; Copy-Item jail.exe C:\jail; icacls C:\jail /grant '*S-1-15-2-1:(OI)(CI)RX' '*S-1-15-2-2:(OI)(CI)RX' | Out-Null
C:\jail\jail.exe h264.mp4
exit 0
