# What one sees, and when, after typing addresses whose server has no https: the title of the window every quarter of a second for eight seconds, and who was asked. old/ beside next/.
$ErrorActionPreference = 'Continue'; mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; . .github\probe\reader.ps1
[Hands]::Sharp(); function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }; $n = 0; function shot($what) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$what.png") }
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force; Get-Service W3SVC -ErrorAction SilentlyContinue | Stop-Service -Force
Add-Content "$env:SystemRoot\System32\drivers\etc\hosts" "`r`n127.0.0.1 server01 printer.local other.local"; $log = "$PWD\out\log.txt"; '' | Set-Content $log -Encoding ascii
$server = Start-Process python ".github\probe\office.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function heard { Start-Sleep -Milliseconds 100; $all = @(Get-Content $log); $new = @($all | Select-Object -Skip $script:seen | Where-Object { $_ }); $script:seen = $all.Count; if ($new) { $new -join '; ' } else { 'nobody' } }; $seen = 0
function titles($ms) { $c = [Diagnostics.Stopwatch]::StartNew(); $was = ''; $o = @(); while ($c.ElapsedMilliseconds -lt $ms) { $t = [Hands]::Title(); if ($t -ne $was) { $o += "$($c.ElapsedMilliseconds) ms '$t'"; $was = $t }; Start-Sleep -Milliseconds 50 }; $o -join ', ' }
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if (-not $zip) { continue }; mkdir "p-$x", "d-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x"; $was_there = $env:LOCALAPPDATA; $env:LOCALAPPDATA = "$PWD\d-$x"
  "=== ${x}: $(& ".\p-$x\hemo.exe" --version), $((Get-CimInstance Win32_OperatingSystem).Caption)"; Start-Process ".\p-$x\hemo.exe" 'http://server01:8080/start'; $env:LOCALAPPDATA = $was_there; Start-Sleep 6; [Hands]::Restore(); $null = heard
  foreach ($t in 'https://printer.local', 'https://printer.local', 'http://printer.local', 'https://printer.local', 'https://other.local', 'http://printer.local/two', 'https://printer.local') { hands key escape wait 300 key ctrl+l wait 400 text $t wait 400; shot "$x-typed"; hands key enter; "  $t`: $(titles 8000); asked: $(heard)" }
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
Stop-Process $server -Force; exit 0
