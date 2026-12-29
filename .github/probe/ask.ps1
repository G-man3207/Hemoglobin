# Does Microsoft Defender, as people have it (watching live, newest signatures, asking the cloud), say anything about our program: the released one by the website's line, and the one of the build in next/ as a download?
$ErrorActionPreference = 'Continue'; mkdir out, got -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
Start-Service WinDefend -ErrorAction SilentlyContinue; Remove-Item 'HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender' -Recurse -Force -ErrorAction SilentlyContinue
# As after a new installation, but it sends no files anywhere, only what it asks the cloud by.
Set-MpPreference -DisableRealtimeMonitoring $false -DisableBehaviorMonitoring $false -DisableIOAVProtection $false -DisableScriptScanning $false -DisableArchiveScanning $false -MAPSReporting Advanced -SubmitSamplesConsent NeverSend -DisableBlockAtFirstSeen $false -PUAProtection Enabled -ErrorAction Continue
foreach ($x in (Get-MpPreference).ExclusionPath) { if ($x) { Remove-MpPreference -ExclusionPath $x -ErrorAction SilentlyContinue } }; foreach ($x in (Get-MpPreference).ExclusionProcess) { if ($x) { Remove-MpPreference -ExclusionProcess $x -ErrorAction SilentlyContinue } }
$t = Get-Date; try { Update-MpSignature -UpdateSource MicrosoftUpdateServer -ErrorAction Stop } catch { try { Update-MpSignature -UpdateSource MMPC -ErrorAction Stop } catch { "signatures: $($_.Exception.Message)" } }; "signatures after $([int]((Get-Date) - $t).TotalSeconds) s"; Start-Sleep 5
$s = Get-MpComputerStatus; "live $($s.RealTimeProtectionEnabled), behaviour $($s.BehaviorMonitorEnabled), downloads $($s.IoavProtectionEnabled), signatures $($s.AntivirusSignatureVersion) of $($s.AntivirusSignatureLastUpdated), engine $($s.AMEngineVersion)"
# A file that every scanner has to know, written in two halves so that nobody minds this script.
$bad = 'X5O!P%@AP[4\PZX54(P^)7CC)7}$' + 'EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*'; try { [IO.File]::WriteAllText("$PWD\got\test.com", $bad); Start-Sleep 4; "the test file is $(if (Test-Path got\test.com) { 'still there' } else { 'gone' }): $((Get-MpThreatDetection -ErrorAction SilentlyContinue | Measure-Object).Count) detections" } catch { "the test file: $($_.Exception.Message)" }
$before = @(Get-MpThreatDetection -ErrorAction SilentlyContinue).Count
function said { @(Get-MpThreatDetection -ErrorAction SilentlyContinue) | Sort-Object InitialDetectionTime | Select-Object -Skip $before | ForEach-Object { $id = $_.ThreatID; "    FOUND $((Get-MpThreat -ThreatID $id -ErrorAction SilentlyContinue).ThreatName): $($_.Resources -join ', ')" } }
"--- the website's line"
try { irm https://www.hemoglobin.io/install.ps1 | iex } catch { "  the line: $($_.Exception.Message)" }; Start-Sleep 6
$exe = "$env:LOCALAPPDATA\Programs\Hemoglobin\hemo.exe"; "  the program is $(if (Test-Path $exe) { "there, $((Get-Item $exe).Length) bytes, $(& $exe --version)" } else { 'not there' })"; Start-Process $exe 'https://example.com/' -ErrorAction Continue; Start-Sleep 12; "  windows: $((Get-Process hemo -ErrorAction SilentlyContinue | Where-Object MainWindowTitle | ForEach-Object MainWindowTitle) -join ', '), $(@(Get-Process hemo -ErrorAction SilentlyContinue).Count) processes"; [Hands]::Shot("$PWD\out\1.png"); said
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
"--- the files of the release, downloaded as by a browser"
foreach ($f in 'hemoglobin-windows-x86_64.zip') { Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/latest/download/$f" -OutFile got\$f -UseBasicParsing; Set-Content got\$f -Stream Zone.Identifier -Value "[ZoneTransfer]`r`nZoneId=3`r`nHostUrl=https://github.com/" }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1; if ($zip) { Copy-Item $zip.FullName got\new.zip; mkdir got\new -Force | Out-Null; Expand-Archive got\new.zip got\new -Force }; mkdir got\old -Force | Out-Null; Expand-Archive got\hemoglobin-windows-x86_64.zip got\old -Force
Get-ChildItem got -Recurse -File | ForEach-Object { "  $($_.FullName.Substring("$PWD".Length + 1)) $($_.Length)" }
$mp = Get-ChildItem "$env:ProgramData\Microsoft\Windows Defender\Platform\*\MpCmdRun.exe", "$env:ProgramFiles\Windows Defender\MpCmdRun.exe" -ErrorAction SilentlyContinue | Select-Object -Last 1
"--- a scan of each"; foreach ($p in "$PWD\got\old", "$PWD\got\new", "$PWD\got\hemoglobin-windows-x86_64.zip", "$env:LOCALAPPDATA\Programs\Hemoglobin") { if (Test-Path $p) { "  $p`: $((& $mp.FullName -Scan -ScanType 3 -File $p 2>&1 | Out-String).Trim() -replace '\s+', ' ')" } }
"--- does the cloud answer: $((& $mp.FullName -ValidateMapsConnection 2>&1 | Out-String).Trim() -replace '\s+', ' ')"
said; "detections besides the test file: $(@(Get-MpThreatDetection -ErrorAction SilentlyContinue).Count - $before)"
Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1116, 1117, 1121, 1123, 1127, 1160 } -MaxEvents 12 -ErrorAction SilentlyContinue | ForEach-Object { "  event $($_.Id): $(($_.Message -split "`n" | Select-Object -First 9 | ForEach-Object { $_.Trim() }) -join ' ')".Substring(0, 260) }
# Smart App Control: on new computers with Windows 11 it lets only programs run that are signed or that the cloud knows. 0: off, 1: on, 2: it still looks whether it would be in the way.
$ci = 'HKLM:\SYSTEM\CurrentControlSet\Control\CI\Policy'; "--- Smart App Control: $((Get-MpComputerStatus).SmartAppControlState), in the registry $((Get-ItemProperty $ci -ErrorAction SilentlyContinue).VerifiedAndReputablePolicyState)"
if (Get-Command citool.exe -ErrorAction SilentlyContinue) {
    Set-ItemProperty $ci VerifiedAndReputablePolicyState 1 -Type DWord; "  switched on: $((& citool.exe -r -json 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; Start-Sleep 5; "  now $((Get-MpComputerStatus).SmartAppControlState)"
    foreach ($p in $exe, "$PWD\got\new\hemo.exe", "$PWD\got\old\hemo.exe") { if (Test-Path $p) { $out = try { (& $p --version 2>&1 | Out-String).Trim() } catch { "REFUSED: $($_.Exception.Message)" }; "  $p`: $out" } }
    # One of our own that nobody can know, for comparison.
    Add-Type -OutputType ConsoleApplication -OutputAssembly "$PWD\got\own.exe" 'public static class P { public static void Main() { System.Console.WriteLine("own program runs"); } }' -ErrorAction Continue; $out = try { (& "$PWD\got\own.exe" 2>&1 | Out-String).Trim() } catch { "REFUSED: $($_.Exception.Message)" }; "  a new program without a signature: $out"
    Start-Process $exe 'https://example.com/' -ErrorAction Continue; Start-Sleep 6; [Hands]::Shot("$PWD\out\sac.png")
    Get-WinEvent -LogName 'Microsoft-Windows-CodeIntegrity/Operational' -MaxEvents 8 -ErrorAction SilentlyContinue | ForEach-Object { "  event $($_.Id): $(($_.Message -replace '\s+', ' '))" }
    Set-ItemProperty $ci VerifiedAndReputablePolicyState 0 -Type DWord; & citool.exe -r -json 2>&1 | Out-Null
}
exit 0
