# When the compositor of Windows reads a window that is drawn with BitBlt: tears.c, on the screens of $env:ONLY ('x 1920x1080,1280x720@144'; those with @ pretend, and only Windows 2022 can do that). ONLY='beside 1280x720@144': on such a screen beside GitHub's own, which stays the first.
$env:ONLY = 'beside 1280x720@144,1280x720@60'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\tears.c /Fetears.exe" | Select-String 'error|warning'
if ($url -eq 'beside') { Invoke-Expression "function pretended { $(${function:pretended}.ToString() -replace '; Start-Sleep 3; "  alone: .*', '') }" }
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
  if ($url -eq 'beside') { "=== beside the first, $size`: $([Roll]::Put([Roll]::Named('Virtual'), 1024, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3; .\tears.exe ($wide - 40) ($high - 80) 1 1024; continue }
  "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3; .\tears.exe ($wide - 40) ($high - 80)
}
exit 0
