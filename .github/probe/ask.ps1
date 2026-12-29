# What keeps the compositor of Windows awake? A plain window draws from rest: one beat of the screen goes by until the compositor wakes up, and it composes only with the next. armed.c, on screens that pretend (Windows 2022) and on GitHub's own (64 a second).
$env:ONLY = 'x 1920x1080@280,1920x1080@60'
# ONLY='x 1920x1080@280,1920x1080@60'
$s = Get-Content .github\probe\roll.ps1 -Raw; $rates = (($env:ONLY -split ' ')[1] -split ',' | Where-Object { $_ -match '@' } | ForEach-Object { "<g_refresh_rate>$(($_ -split '@')[1])</g_refresh_rate>" } | Sort-Object -Unique) -join ''
$s = $s.Replace('Set-Content C:\Virtual', '$xml = $xml.Replace("</global>", "$rates</global>"); Set-Content C:\Virtual'); Invoke-Expression $s.Substring(0, $s.IndexOf('foreach ($size in $sizes) {')); $sizes = ($env:ONLY -split ' ')[1] -split ','
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\armed.c /Fearmed.exe" | Select-String 'error'
foreach ($size in $sizes) {
  $part, $rate = $size -split '@'; $wide, $high = $part -split 'x' | ForEach-Object { [int]$_ }; if ($rate -and -not $has_one) { $has_one = $true; pretended }; "=== $size`: $([Roll]::Put([Roll]::First(), 0, 0, $wide, $high, [int]$rate, $false)), now $([Roll]::Devices())"; Start-Sleep 3
  foreach ($how in @('rest', 60), @('notouch', 60), @('touch', 60), @('flush', 60), @('blank', 60), @('clock', 60), @('pixel', 60), @('after', 40, 1), @('after', 40, 2), @('after', 40, 3), @('after', 40, 4), @('after', 40, 5), @('after', 40, 7), @('after', 40, 10), @('rest', 60)) { & .\armed.exe @how } }
exit 0
