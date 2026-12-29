# The very first start of a version on a computer that has not read its fonts yet: when the window comes, when the list of all fonts is there, and how much everything read from the disk until then. One value a machine: ONLY=old or ONLY=next (old/ and next/ of win-probe.sh) says whose. The other one goes second, from memory.
$env:ONLY = 'next'
mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
foreach ($x in 'old', 'next') { $zip = Get-ChildItem $x -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; mkdir "p-$x" -Force | Out-Null; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName -C "p-$x" hemo.exe }
function disk { $d = Get-CimInstance Win32_PerfRawData_PerfDisk_PhysicalDisk -Filter "Name='_Total'"; @($d.DiskReadBytesPersec, $d.DiskReadsPersec) }
'<!DOCTYPE html><title>first</title><p>Text' | Set-Content first.html
$null = disk; $order = if ($env:ONLY -eq 'old') { 'old', 'next' } else { 'next', 'old' }
foreach ($x in $order) {
  $data = "$PWD\d-$x"; mkdir $data -Force | Out-Null; $was = $env:LOCALAPPDATA; $before = disk; $c = [System.Diagnostics.Stopwatch]::StartNew()
  $env:LOCALAPPDATA = $data; $p = Start-Process "$PWD\p-$x\hemo.exe" "$PWD\first.html" -PassThru; $env:LOCALAPPDATA = $was; $null = $p.Handle; $window = $list = 0
  while ($c.ElapsedMilliseconds -lt 25000 -and -not $list) { if (-not $window -and [Hands]::Find('Hemoglobin')) { $window = $c.ElapsedMilliseconds }; if (Test-Path "$data\Hemoglobin\Cache\fonts") { $list = $c.ElapsedMilliseconds }; Start-Sleep -Milliseconds 5 }
  $after = disk; $p.Refresh(); "$x, $(if ($x -eq $order[0]) { 'FIRST' } else { 'then' }): window after $window ms, list after $list ms, $([int]$p.TotalProcessorTime.TotalMilliseconds) ms of the processor, $([Math]::Round(($after[0] - $before[0]) / 1MB, 1)) MB in $($after[1] - $before[1]) reads from the disk"
  Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2
}
exit 0
