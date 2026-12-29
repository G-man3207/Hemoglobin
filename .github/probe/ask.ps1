# Smart App Control of Windows 11, switched on as on many new computers: which of our programs does it let run? The releases one after the other, hemo.exe and the copy for the start menu that install.ps1 and an update make of it (one byte is another one), the build in next/, and a small program of our own that nobody can know. ON=windows-11-arm, the only real Windows 11 there.
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; mkdir out, got -Force | Out-Null
Get-Process WWAHost, CloudExperienceHost*, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force
function for_the_menu($from, $to) { $p = [IO.File]::ReadAllBytes($from); $p[[BitConverter]::ToInt32($p, 60) + 92] = 2; [IO.File]::WriteAllBytes($to, $p) }
foreach ($v in '0.6.8', '0.6.7', '0.6.6', '0.6.4', '0.5.0') { mkdir "got\$v" -Force | Out-Null; try { Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/download/v$v/hemoglobin-windows-x86_64.zip" -OutFile "got\$v.zip" -UseBasicParsing -ErrorAction Stop; & "$env:SystemRoot\System32\tar.exe" -xf "got\$v.zip" -C "got\$v"; for_the_menu "$PWD\got\$v\hemo.exe" "$PWD\got\$v\Hemoglobin.exe" } catch { "$v`: $($_.Exception.Message)" } }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { mkdir got\new -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C got\new; for_the_menu "$PWD\got\new\hemo.exe" "$PWD\got\new\Hemoglobin.exe" }
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath; "#include <stdio.h>`nint main() { printf(`"it runs $(Get-Random)`"); return 0; }" | Set-Content own.c -Encoding ascii
$bat = Get-ChildItem "$vs\VC\Auxiliary\Build\vcvars*64.bat" | Where-Object Name -match 'arm64.bat|vcvars64.bat' | Select-Object -First 1; cmd /c "`"$($bat.FullName)`" >nul && cl /nologo own.c /Fegot\own.exe" 2>&1 | Out-Null
$ci = 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy'; "Smart App Control: $((Get-MpComputerStatus).SmartAppControlState), in the registry $((Get-ItemProperty $ci -ErrorAction SilentlyContinue).VerifiedAndReputablePolicyState)"
function try_all($when) { foreach ($p in Get-ChildItem got -Recurse -Filter *.exe | Sort-Object FullName) { $o = "$PWD\out\said"; $t = Get-Date
    # The copy for the menu has no terminal: whether Windows starts it is all that counts.
    $said = try { $x = Start-Process $p.FullName '--version' -PassThru -Wait -WindowStyle Hidden -ErrorAction Stop; "runs, status $($x.ExitCode)" } catch { "REFUSED: $(($_.Exception.Message -replace '\s+', ' ').Substring(0, [Math]::Min(110, ($_.Exception.Message -replace '\s+', ' ').Length)))" }
    "  $when, $($p.FullName.Substring("$PWD\got\".Length)): $said ($([int]((Get-Date) - $t).TotalMilliseconds) ms, sha256 $((Get-FileHash $p.FullName).Hash.Substring(0, 12)))" } }
try_all 'off'
Set-ItemProperty $ci VerifiedAndReputablePolicyState 1 -Type DWord; $null = & citool.exe -r -json 2>&1; Start-Sleep 5; "switched on: now $((Get-MpComputerStatus).SmartAppControlState)"
try_all 'on'; Start-Sleep 60; try_all 'on, a minute later'
"--- the line of the website, on"; try { irm https://www.hemoglobin.io/install.ps1 | iex } catch { "  it says: $($_.Exception.Message)" }
Get-WinEvent -LogName 'Microsoft-Windows-CodeIntegrity/Operational' -MaxEvents 60 -ErrorAction SilentlyContinue | Where-Object Id -in 3077, 3033 | ForEach-Object { if ($_.Message -match 'got\\\S+|Programs\\Hemoglobin\\\S+') { "  refused by the event $($_.Id): $($Matches[0])" } } | Sort-Object -Unique
Set-ItemProperty $ci VerifiedAndReputablePolicyState 0 -Type DWord; $null = & citool.exe -r -json 2>&1; exit 0
