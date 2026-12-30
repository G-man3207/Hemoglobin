# In which form Windows takes a sheet soonest: dibs.cs, with its own PDF printer and with the XPS one.
mkdir out -Force | Out-Null; Add-Type -AssemblyName System.Drawing; Add-Type -Path .github\probe\dibs.cs -ReferencedAssemblies System.Drawing
$printed = 'C:\Users\Public\printed.pdf'; Add-PrinterPort $printed; Add-Printer 'Into a file' -DriverName 'Microsoft Print To PDF' -PortName $printed; Start-Sleep 2
"$((Get-CimInstance Win32_Processor | Select-Object -First 1).Name) x $env:NUMBER_OF_PROCESSORS; drivers: $((Get-PrinterDriver).Name -join ', ')"
foreach ($turn in 1, 2) { foreach ($way in '32', '24', '8', '32 trim', '24 trim', '24 rows1', '24 rows4', '24 rows16', '32 rows4', '8 rows4', 'png') { [Dibs]::Print('Into a file', $printed, $way, 12); if ($turn -eq 1) { Copy-Item $printed "out\$($way -replace ' ', '-').pdf" -ErrorAction SilentlyContinue } } }
exit 0
