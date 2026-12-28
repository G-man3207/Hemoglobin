# A film below the window's picture, by Direct3D and DirectComposition: layer.c, twice with the first card that Windows names and once without a card (5).
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
clang -O2 -Wno-everything -o layer.exe .github\probe\layer.c -luser32 -lgdi32 2>&1 | Select-Object -First 20
foreach ($k in 1, 1, 5) { "--- $k"; $p = Start-Process .\layer.exe $k -PassThru -NoNewWindow -RedirectStandardOutput "out\said-$k.txt"
  foreach ($i in 1..60) { Start-Sleep -Milliseconds 250; $p.Refresh(); if ($p.HasExited -or $p.MainWindowTitle -eq 'shot') { break } }; Start-Sleep -Milliseconds 300; [Hands]::Shot("$PWD\out\layer-$k.png")
  if (-not $p.WaitForExit(40000)) { 'it stands still'; $p.Kill() }; Get-Content "out\said-$k.txt"; "ended with $($p.ExitCode)" }
exit 0
