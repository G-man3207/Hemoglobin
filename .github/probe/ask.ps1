# How Microsoft's decoder for H.264 wants to be spoken to: drain.c.
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\drain.c /Fedrain.exe" | Select-String 'error|warning C4[0-6]' | Select-Object -First 12
curl.exe -sfL -m 120 -o h264.mp4 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/1080/Big_Buck_Bunny_1080_10s_5MB.mp4'
curl.exe -sfL -m 120 -o small.mp4 'https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4'
foreach ($f in 'h264.mp4', 'small.mp4') { & .\drain.exe $f }
exit 0
