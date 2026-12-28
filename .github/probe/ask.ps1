# Copies and both sides of the paper: what comes out at printers that write into files, PDF, PostScript and PCL 6, all of Windows itself.
$env:ONLY = 'ipp'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$server = Start-Process python ".github\probe\serve.py `"$PWD\out\said.txt`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition
function ours { $A::RootElement.FindAll($S::Children, (New-Object System.Windows.Automation.PropertyCondition $A::ClassNameProperty, 'Hemoglobin')) }
function named($name) { foreach ($w in ours) { foreach ($e in $w.FindAll($S::Descendants, $any)) { if ($e.Current.Name -match $name) { $e } } } }
function point($name) { $e = named $name | Where-Object { -not $_.Current.IsOffscreen -and $_.Current.BoundingRectangle.Width -gt 0 } | Select-Object -First 1; if (-not $e) { "  not there: $name"; return }; $b = $e.Current.BoundingRectangle; $r = [Hands]::Place(); hands click ([int]($b.X + $b.Width / 2 - $r.X)) ([int]($b.Y + $b.Height / 2 - $r.Y)) wait 300 }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
$usual = New-Object -ComObject WScript.Network; $all = @(); $sent = 0
$jobs = "$PWD\out\jobs.txt"; '' | Set-Content $jobs -Encoding utf8; $ipp = Start-Process python ".github\probe\ipp.py 8631 `"$jobs`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$known = @(Get-Printer | ForEach-Object { $_.Name })
try { Add-Printer -IppURL 'http://127.0.0.1:8631/ipp/print' -ErrorAction Stop } catch { "In the network: $_" }
$net = $null; foreach ($k in 1..20) { $net = Get-Printer | Where-Object { $_.Name -notin $known } | Select-Object -First 1; if ($net) { break }; Start-Sleep 1 }
if ($net) { Start-Sleep 3; $all += , @($net.Name, $jobs); "In the network: $((Get-Printer $net.Name | Select-Object Name, DriverName, PortName | ConvertTo-Json -Compress)) $((Get-PrintConfiguration $net.Name -ErrorAction SilentlyContinue | Select-Object DuplexingMode, Collate, PaperSize | ConvertTo-Json -Compress))" } else { "no new printer: $((Get-Printer | ForEach-Object { $_.Name }) -join ', ')"; Get-Content $jobs | Select-Object -Last 5 }
if ($env:ONLY -ne 'ipp') { foreach ($p in @('To PDF', 'Microsoft Print To PDF', 'pdf'), @('To PostScript', 'Microsoft PS Class Driver', 'ps'), @('To PCL', 'Microsoft PCL6 Class Driver', 'pcl')) {
  $f = "C:\Users\Public\paper.$($p[2])"
  try { if (-not (Get-PrinterDriver $p[1] -ErrorAction SilentlyContinue)) { Add-PrinterDriver $p[1] -ErrorAction Stop }; Add-PrinterPort $f -ErrorAction Stop; Add-Printer $p[0] -DriverName $p[1] -PortName $f -ErrorAction Stop; $all += , @($p[0], $f); "$($p[0]): $((Get-PrintConfiguration $p[0] | Select-Object DuplexingMode, Collate, PaperSize | ConvertTo-Json -Compress))" } catch { "$($p[0]): $_" }
}
}
foreach ($p in $all) {
  "--- $($p[0]) can: $((Get-PrinterProperty $p[0] -ErrorAction SilentlyContinue | Where-Object { $_.PropertyName -match 'Duplex|Config' } | ForEach-Object { "$($_.PropertyName)=$($_.Value)" }) -join ', ')"
  foreach ($q in Get-PrinterProperty $p[0] -ErrorAction SilentlyContinue | Where-Object { $_.PropertyName -match 'Duplex' }) { foreach ($v in 'Installed', 'TRUE', 'True', '1') { try { Set-PrinterProperty $p[0] -PropertyName $q.PropertyName -Value $v -ErrorAction Stop; "  $($q.PropertyName) is $v"; break } catch { } } }
  try { Set-PrintConfiguration $p[0] -DuplexingMode TwoSidedLongEdge -ErrorAction Stop; "  set up for both sides: $((Get-PrintConfiguration $p[0]).DuplexingMode)"; Set-PrintConfiguration $p[0] -DuplexingMode OneSided } catch { "  $_" }
}
Add-Type -Name Dev -Namespace W -MemberDefinition '[DllImport("winspool.drv", CharSet = CharSet.Unicode)] public static extern int DeviceCapabilitiesW(string device, string port, ushort what, System.IntPtr output, System.IntPtr mode);'
foreach ($p in $all) { "--- $($p[0]): Windows says of both sides $([W.Dev]::DeviceCapabilitiesW($p[0], $p[1], 7, [IntPtr]::Zero, [IntPtr]::Zero)), most copies $([W.Dev]::DeviceCapabilitiesW($p[0], $p[1], 18, [IntPtr]::Zero, [IntPtr]::Zero))" }
Start-Process .\hemo.exe 'http://127.0.0.1:8765/paper.html'; Start-Sleep 5; hands by 1 1 click 500 500 wait 500
foreach ($p in $all) {
  "=== $($p[0])"; $usual.SetDefaultPrinter($p[0])
  foreach ($how in 'as it is', 'both sides', '3 copies, both sides, landscape') {
    if ($p[1] -ne $jobs) { Remove-Item $p[1] -ErrorAction SilentlyContinue }; $before = @(Get-Content $jobs -Encoding utf8 | Where-Object { $_ }).Count
    hands key ctrl+p wait 2500
    if ($how -match '3 copies') { point '^Copies'; hands key ctrl+a wait 100 text '3' wait 200 }
    if ($how -match 'both sides') { point '^Both sides' }; if ($how -match 'landscape') { point '^Landscape'; hands wait 800 }
    if ($how -ne 'as it is') { shot "$($p[0])-$how" }
    $e = named '^Print$' | Where-Object { $_.Current.ControlType.ProgrammaticName -match 'Button' } | Select-Object -Last 1; if ($e) { try { $e.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke() } catch { "  $_" } } else { '  no button' }; hands wait 1500
    if ($p[1] -eq $jobs) { foreach ($k in 1..30) { Start-Sleep 1; if (@(Get-Content $jobs -Encoding utf8 | Where-Object { $_ -match 'bytes that begin' }).Count -gt $sent) { break } }; $sent = @(Get-Content $jobs -Encoding utf8 | Where-Object { $_ -match 'bytes that begin' }).Count; "  ${how}:"; @(Get-Content $jobs -Encoding utf8 | Where-Object { $_ }) | Select-Object -Skip $before | ForEach-Object { "      $_" }; hands wait 1000; continue }
    foreach ($k in 1..40) { $l = (Get-Item $p[1] -ErrorAction SilentlyContinue).Length; Start-Sleep -Milliseconds 500; if ($l -and $l -eq (Get-Item $p[1]).Length -and -not (Get-PrintJob $p[0] -ErrorAction SilentlyContinue)) { break } }
    if (-not (Test-Path $p[1])) { "  ${how}: nothing came"; shot "nothing-$how"; hands key escape wait 500; continue }
    $b = [IO.File]::ReadAllBytes($p[1]); $t = [Text.Encoding]::GetEncoding(28591).GetString($b)
    $said = switch -regex ($p[0]) {
      'PDF' { "$([regex]::Matches($t, '/Type\s*/Page[^s]').Count) pages" }
      'PostScript' { "pages $(([regex]::Matches($t, '%%Pages:[^\r\n]*') | ForEach-Object { $_.Value }) -join ' '), page marks $([regex]::Matches($t, '(?m)^%%Page:').Count), $((([regex]::Matches($t, '(?i)[^\r\n]*(Duplex|Tumble|NumCopies|Collate|#copies)[^\r\n]*') | ForEach-Object { $_.Value.Trim() }) | Select-Object -Unique -First 12) -join ' | ')" }
      'PCL' { "simplex marks $([regex]::Matches($t, '\xF8\x34').Count), duplex marks $([regex]::Matches($t, '\xF8\x35').Count) " + (([regex]::Matches($t, '@PJL[^\r\n]*') | ForEach-Object { $_.Value }) | Where-Object { $_ -match 'DUPLEX|BINDING|COPIES|QTY|COLLATE' } | Select-Object -Unique) -join ' | ' }
    }
    "  ${how}: $($b.Length) bytes, $said"; Copy-Item $p[1] "out\$($p[0] -replace ' ', '-')-$($how -replace '\W+', '-')$([IO.Path]::GetExtension($p[1]))"
    hands wait 500
  }
}
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Stop-Process $server, $ipp -Force
exit 0
