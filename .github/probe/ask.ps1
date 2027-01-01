# WHAT A POWER CUT LEAVES OF A DOWNLOAD ON NTFS: the disk with the downloads is a file (C:\V.vhd); image.py reads what that disk itself has, past all that Windows still keeps in memory, within about a second, into another one that is mounted as W:, as after a cut. A file of 200 MB: in its middle (the server stops sending, 0 and 5 s later), and 0, 2, 10 and 30 s after it was through. Ours (next/), Edge and Chrome: under which name is what there, and how much of it is zeros instead of the file. ONLY='next,edge 0,2': these browsers, these seconds after the end.
$env:ONLY = 'next 0,2,10,30'
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; $ProgressPreference = 'SilentlyContinue'
$whos, $ends = "$env:ONLY" -split ' '; $whos = if ($whos) { $whos -split ',' } else { 'next', 'edge', 'chrome' }; $ends = if ($ends) { $ends -split ',' } else { 0, 2, 10, 30 }
$log = "$PWD\out\sent.txt"; '' | Set-Content $log -Encoding ascii; $server = Start-Process python ".github\probe\big.py `"$log`"" -PassThru -WindowStyle Hidden; $at = 'http://127.0.0.1:8765'; foreach ($i in 1..80) { & "$env:SystemRoot\System32\curl.exe" -s -o NUL "$at/there"; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep -Milliseconds 500 }
"$((Get-CimInstance Win32_OperatingSystem).Caption)"; Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "next: $(.\hemo.exe --version)" }
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'; Set-ItemProperty $key '{374DE290-123F-4565-9164-39C4925E467B}' 'V:\d' -Type ExpandString
function disk($what) { $what | Set-Content dp.txt -Encoding ascii; diskpart /s dp.txt | Out-String }
function gone { Get-Process hemo, msedge, chrome -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep 2 }
function cut($who, $what, $secs) {
  $null = disk "create vdisk file=C:\V.vhd maximum=500 type=expandable`nselect vdisk file=C:\V.vhd`nattach vdisk`ncreate partition primary`nformat fs=ntfs quick label=V`nassign letter=V"; Start-Sleep 2; mkdir V:\d -Force | Out-Null; Write-VolumeCache V
  $url = "$at/big.bin?$(if ($what -eq 'middle') { 'half' })"; $home0 = "$env:TEMP\cut-$(Get-Random)"; $mark = @(Get-Content $log).Count
  if ($who -eq 'next') { $was = $env:LOCALAPPDATA; $env:LOCALAPPDATA = $home0; mkdir $home0 | Out-Null; Start-Process .\hemo.exe $url; $env:LOCALAPPDATA = $was } else { $exe = if ($who -eq 'edge') { "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" } else { 'C:\Program Files\Google\Chrome\Application\chrome.exe' }; Start-Process $exe "--user-data-dir=$home0", '--no-first-run', '--no-default-browser-check', $url }
  $c = [Diagnostics.Stopwatch]::StartNew(); $came = $false
  while ($c.Elapsed.TotalSeconds -lt 90) { if ($what -eq 'middle') { if (@(Get-Content $log | Select-Object -Skip $mark | Where-Object { $_ -match '^half' })) { $came = $true; break } } elseif ((Test-Path V:\d\big.bin) -and (Get-Item V:\d\big.bin).Length -eq 200MB) { $came = $true; break }; Start-Sleep -Milliseconds 40 }
  $line = "$who, $(if ($what -eq 'middle') { "in the middle, $secs s after 100 MB were sent" } else { "$secs s after it was through" })"; if (-not $came) { "  $line`: IT DID NOT COME ($((Get-ChildItem V:\d -Force -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) $($_.Length)" }) -join ', '))" }
  Start-Sleep $secs; $n = (Get-Partition -DriveLetter V).DiskNumber; $made = python -I .github\probe\image.py "\\.\PhysicalDrive$n" C:\W.vhd; $here = python -I .github\probe\whole.py V:\d; gone
  $null = disk "select vdisk file=C:\V.vhd`ndetach vdisk"; Start-Sleep 1; $dp = disk "select vdisk file=C:\W.vhd`nattach vdisk`nonline disk noerr`nattributes disk clear readonly noerr`nselect partition 1`nassign letter=W noerr"; Start-Sleep 2
  if (Test-Path W:\) { "  $line ($made): on the disk $(python -I .github\probe\whole.py W:\d)"; "      (what programs saw then: $here)" } else { "  $line`: NO DISK W: $($dp -replace '\s+', ' ')" }
  $null = disk "select vdisk file=C:\W.vhd`ndetach vdisk"; Start-Sleep 1; Remove-Item C:\V.vhd, C:\W.vhd -Force -ErrorAction SilentlyContinue }
foreach ($who in $whos) { "=== $who"; foreach ($s in 0, 5) { cut $who 'middle' $s }; foreach ($s in $ends) { cut $who 'end' ([int]$s) } }
Stop-Process $server -Force -ErrorAction SilentlyContinue; exit 0
