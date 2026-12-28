# When the compositor of Windows reads a window that is drawn with BitBlt: tears.c, on the screens of $env:ONLY ('x 1920x1080,1280x720@144'; those with @ pretend, and only Windows 2022 can do that).
$env:ONLY = 'x 1280x720@60,1280x720@144'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\tears.c /Fetears.exe" | Select-String 'error|warning'
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
  "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3; .\tears.exe ($wide - 40) ($high - 80)
}
exit 0
