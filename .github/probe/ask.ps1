# What there is to look into programs with.
mkdir out -Force | Out-Null
$kit = 'C:\Program Files (x86)\Windows Kits\10'
Get-ChildItem "$kit\Windows Performance Toolkit" -Filter *.exe -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) $($_.Length)" }
foreach ($x in 'xperf', 'wpr', 'tracerpt', 'logman', 'llvm-symbolizer', 'llvm-pdbutil', 'llvm-nm', 'llvm-readobj', 'clang', 'dotnet', 'cl', 'fxc') { "$x`: $((Get-Command $x -ErrorAction SilentlyContinue).Source)" }
clang --version | Select-Object -First 1
Get-ChildItem "$kit\bin" -Recurse -Filter fxc.exe -ErrorAction SilentlyContinue | ForEach-Object FullName
Get-ChildItem "$kit\Include" -Recurse -Filter dcomp.h -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName; Copy-Item $_.FullName out\ -Force }
Get-ChildItem "$env:SystemRoot\System32\d3dcompiler_47.dll", "$env:SystemRoot\System32\dcomp.dll", "$env:SystemRoot\System32\d3d10warp.dll" | ForEach-Object { "$($_.Name) $($_.VersionInfo.FileVersion)" }
exit 0
