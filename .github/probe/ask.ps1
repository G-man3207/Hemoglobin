# When the compositor of Windows reads a window that is drawn with BitBlt: tears.c, on the screens of $env:ONLY ('x 1920x1080,1280x720@144'; those with @ pretend, and only Windows 2022 can do that). ONLY='beside 1280x720@144': on such a screen beside GitHub's own, which stays the first. ONLY='twins 60+144,144+60': two that pretend, the first and the second, and first by which clock a window hears of the beats on each (two.c); 'twins-row ...': the second screen again, but by the beats that the compositor names.
$env:ONLY = 'x 1920x1080@60,1280x720@60,1920x1080@144'
$s = Get-Content .github\probe\roll.ps1 -Raw; Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {'))
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\tears.c /Fetears.exe" | Select-String 'error|warning'
if ($url -eq 'beside') { Invoke-Expression "function pretended { $(${function:pretended}.ToString() -replace '; Start-Sleep 3; "  alone: .*', '') }" }
$rows = if ($url -eq 'twins-row') { $url = 'twins'; 'row' }
if ($url -eq 'twins') {
  cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\two.c /Fetwo.exe" | Select-String 'error|warning'
  Invoke-Expression "function pretended { $(${function:pretended}.ToString() -replace 'Set-Content C:', '$xml = $xml -replace ''<count>1</count>'', ''<count>2</count>''; Set-Content C:') }"; pretended; "now $([Roll]::Devices())"
  $both = @([regex]::Matches([Roll]::Devices(), '\\\\\.\\DISPLAY\d+(?= Virtual)') | ForEach-Object Value); "two: $($both -join ', ')"
  foreach ($pair in $sizes) { $a, $b = $pair -split '\+'; "=== the first with $a, the second with $b`: $([Roll]::Put($both[0], 0, 0, 1280, 720, [int]$a, $true)), $([Roll]::Put($both[1], 1280, 0, 1280, 720, [int]$b, $false)), now $([Roll]::Devices())"; Start-Sleep 4; if (-not $rows) { .\two.exe }; .\tears.exe 1240 640 1 1280 $rows }
  exit 0
}
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }
  if ($url -eq 'beside') { "=== beside the first, $size`: $([Roll]::Put([Roll]::Named('Virtual'), 1024, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3; .\tears.exe ($wide - 40) ($high - 80) 1 1024; continue }
  "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3; .\tears.exe ($wide - 40) ($high - 80)
}
exit 0
