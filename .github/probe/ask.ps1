# What a person sees who opens a link while the browser hangs: a message of the system, and in a terminal a line. By fresh.
mkdir out -Force | Out-Null
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe
Add-Type -Namespace N -Name T -MemberDefinition '[DllImport("ntdll")] public static extern int NtSuspendProcess(IntPtr h); [DllImport("ntdll")] public static extern int NtResumeProcess(IntPtr h);'
$p = Start-Process "$PWD\hemo.exe" 'https://example.com/' -PassThru; Start-Sleep 6; [Hands]::Shot("$PWD\out\1-runs.png")
[N.T]::NtSuspendProcess($p.Handle) | Out-Null
# As another program opens it: from the shell, without a console.
Start-Process explorer.exe "`"$PWD\hemo.exe`""; $t = Get-Date
foreach ($i in 1..16) { Start-Sleep 1; "$([int]((Get-Date) - $t).TotalSeconds) s: in front $([Hands]::Front()), hemo: $(@(Get-Process hemo).Count)" }
[Hands]::Shot("$PWD\out\2-busy.png")
# In a terminal.
cmd /c "hemo.exe https://example.org/ & echo ended with %errorlevel%" 2>&1
[N.T]::NtResumeProcess($p.Handle) | Out-Null; Start-Sleep 3; [Hands]::Shot("$PWD\out\3-on.png"); "in front: $([Hands]::Front()), title $([Hands]::Title())"
Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force
exit 0
