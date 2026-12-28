# How even the beats of the screen are: beats.c, first with the desktop alone and then with something that moves on it.
mkdir out -Force | Out-Null
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul && cl /nologo /O2 .\.github\probe\beats.c /Febeats.exe" | Select-String 'error|warning'
"--- the desktop alone"; .\beats.exe
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
$moves = Start-Process powershell '-NoProfile', '-Command', 'Add-Type -AssemblyName System.Windows.Forms, System.Drawing; $f = New-Object System.Windows.Forms.Form; $f.Bounds = "50,50,800,600"; $f.StartPosition = "Manual"; $t = New-Object System.Windows.Forms.Timer; $t.Interval = 10; $script:n = 0; $t.add_Tick({ $script:n++; $f.BackColor = [System.Drawing.Color]::FromArgb(255, $script:n % 256, 80, 80) }); $t.Start(); $f.ShowDialog()' -PassThru; Start-Sleep 5
"--- something moves"; .\beats.exe; Stop-Process $moves -Force
exit 0
