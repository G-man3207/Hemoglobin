# Two screens with different rates (GitHub's own with 64 pictures a second is the first, and one that pretends stands beside it; only Windows 2022 can do that): two.c, by which clock a window hears of the beats on each of them. ONLY='x 144,60': the rates of the second.
$env:ONLY = 'x 144,60'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\two.c /Fetwo.exe" | Select-String 'error|warning'
Invoke-Expression "function beside { $(${function:pretended}.ToString() -replace '; Start-Sleep 3; "  alone: .*', '') }"; beside
$first = [Roll]::First(); $two = [Roll]::Named('Virtual')
foreach ($rate in $sizes) { "=== the second with $rate`: $([Roll]::Put($two, 1024, 0, 1280, 720, [int]$rate, $false)), $([Roll]::Devices())"; Start-Sleep 3; .\two.exe }
"=== the second one, now the first: $([Roll]::Put($two, 0, 0, 1280, 720, [int]$sizes[0], $true)), $([Roll]::Put($first, 1280, 0, 1024, 768, 0, $false)), $([Roll]::Devices())"; Start-Sleep 3; .\two.exe
exit 0
