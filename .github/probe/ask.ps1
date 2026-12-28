# Which films Windows can unpack by itself, and what that costs: mft.c.
mkdir out -Force | Out-Null
Get-WindowsFeature *Media* -ErrorAction SilentlyContinue | Format-Table Name, InstallState | Out-String
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\mft.c /Femft.exe" | Select-String 'error|warning' | Select-Object -First 12
$from = 'https://test-videos.co.uk/vids/bigbuckbunny'; $name = 'Big_Buck_Bunny_1080_10s_5MB'
foreach ($x in @('h264.mp4', "mp4/h264/1080/$name.mp4"), @('vp9.webm', "webm/vp9/1080/$name.webm"), @('av1.mp4', "mp4/av1/1080/$name.mp4")) { curl.exe -sfL -m 120 -o $x[0] "$from/$($x[1])" }
if (Test-Path mft.exe) { .\mft.exe h264.mp4 vp9.webm av1.mp4; "ended with $LASTEXITCODE" }
Get-AppxPackage *VideoExtension* -AllUsers -ErrorAction SilentlyContinue | Format-Table Name, Version | Out-String
exit 0
