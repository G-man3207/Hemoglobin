# Installs the zip of this folder the way people do it with the newest release, once more while it runs, and looks at what that leaves behind.
$ErrorActionPreference = 'Stop'
$at, $to = 'http://127.0.0.1:8766', "$env:LOCALAPPDATA\Programs\Hemoglobin"
function want($is, $what) { if (-not $is) { throw "wrong: $what" }; "ok: $what" }
function path { (Get-Item HKCU:\Environment).GetValue('Path', '', 'DoNotExpandEnvironmentNames') }
mkdir web -Force | Out-Null
(Get-Content install.ps1 -Raw).Replace('https://github.com/G-man3207/Hemoglobin/releases/latest/download', $at) | Set-Content web\install.ps1
# With the list of sums that each release has.
function offer { "$((Get-FileHash web\hemoglobin-windows-x86_64.zip).Hash.ToLower())  hemoglobin-windows-x86_64.zip" | Set-Content web\SHA256SUMS -Encoding ascii }
Copy-Item hemoglobin-windows-x86_64.zip web; offer
$server = Start-Process python "-m http.server 8766 --bind 127.0.0.1 --directory web" -PassThru -WindowStyle Hidden
Start-Sleep 2
try {
    Set-ItemProperty HKCU:\Environment Path '%USERPROFILE%\bin' -Type ExpandString
    $said = powershell -NoProfile -Command "irm $at/install.ps1 | iex; 'then: ' + (hemo --version); (Get-Variable to, new, path -ErrorAction SilentlyContinue).Count" | Out-String
    $said
    want ($said -match 'hemo \S+ is in ' -and $said -match 'in your PATH now' -and $said -match 'then: hemo ' -and $said -match '(?m)^0\s*$') 'it installs with Windows PowerShell, runs at once by its name, and leaves nothing else there'
    want ((path) -eq "%USERPROFILE%\bin;$to") 'its folder is in the PATH, and the rest of that stays as it was'
    $link = "$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"
    $about = "HKCU:\$((Get-ItemProperty HKCU:\Software\RegisteredApplications).Hemoglobin)"
    $opens = (Get-Item "HKCU:\Software\Classes\$((Get-ItemProperty "$about\URLAssociations").https)\shell\open\command").GetValue('')
    want ((New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath -eq "$to\Hemoglobin.exe" -and $opens -eq "`"$to\Hemoglobin.exe`" --link `"%1`"") 'it is in the start menu, and among the browsers that Windows knows'
    $kind = { $b = [IO.File]::ReadAllBytes("$to\$args"); $b[[BitConverter]::ToInt32($b, 60) + 92] }
    want ((& $kind hemo.exe) -eq 3 -and (& $kind Hemoglobin.exe) -eq 2 -and (Get-Item "$to\Hemoglobin.exe").VersionInfo.FileDescription -eq 'Hemoglobin') 'one is for terminals and one is not, and both say what they are'

    & "$to\hemo.exe" open 'data:text/html,<p>before'
    # Another one by its size, so that nobody takes the one for the other.
    Expand-Archive web\hemoglobin-windows-x86_64.zip next
    $f = [IO.File]::Open("$PWD\next\hemo.exe", 'Append'); $f.WriteByte(0); $f.Close()
    Compress-Archive next\* web\hemoglobin-windows-x86_64.zip -Force; offer
    'exe', 'old' | ForEach-Object { 'mine' | Set-Content "$to\mine.$_" }
    $said = pwsh -NoProfile -Command "irm $at/install.ps1 | iex" | Out-String
    $said
    want ((Get-Item "$to\hemo.exe").Length -eq (Get-Item next\hemo.exe).Length -and $said -notmatch 'PATH') 'another one takes its place while it runs, with PowerShell 7'
    & "$to\hemo.exe" open 'data:text/html,<p>after'
    $all = Get-CimInstance Win32_Process | Where-Object ExecutablePath -like "$to\*"
    $all | Format-Table ProcessId, ExecutablePath, CommandLine | Out-String -Width 200
    want ($all.Count -gt 1 -and -not ($all | Where-Object ExecutablePath -notlike '*.old' | Where-Object CommandLine -like '*--page*')) 'the browser that ran goes on with pages of its own version'
    & "$to\hemo.exe" quit
    Start-Sleep 2
    powershell -NoProfile -Command "irm $at/install.ps1 | iex"
    Get-ChildItem $to | Format-Table Name, Length
    want (-not (Get-ChildItem $to | Where-Object Name -notin hemo.exe, Hemoglobin.exe, remove.ps1, LICENSE, UNICODE-LICENSE.txt, HYPHENS-LICENSE.txt, mine.exe, mine.old)) 'nothing old stays behind'
    want ("$(Get-Content "$to\mine.exe", "$to\mine.old")" -eq 'mine mine') 'files of somebody else in that folder stay'
    Remove-Item "$to\mine.*"

    # A file that its sum isn't for, and then some program that opens no page: the one that is there stays.
    Copy-Item C:\Windows\System32\where.exe next\hemo.exe -Force
    Compress-Archive next\* web\hemoglobin-windows-x86_64.zip -Force
    $ErrorActionPreference = 'Continue'
    $said = powershell -NoProfile -Command "irm $at/install.ps1 | iex" 2>&1 | Out-String
    want ($LASTEXITCODE -ne 0 -and $said -match 'not the one that its sum says' -and (Get-ChildItem $to).Count -eq 6) 'nothing comes that its sum is not for'
    offer
    $said = powershell -NoProfile -Command "irm $at/install.ps1 | iex" 2>&1 | Out-String
    $said
    want ($LASTEXITCODE -ne 0 -and $said -match 'does not run here' -and (Get-ChildItem $to).Count -eq 6 -and (& "$to\hemo.exe" --version) -match '^hemo') "what doesn't run doesn't come"
    Copy-Item hemoglobin-windows-x86_64.zip web -Force; offer
    $remove = (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Hemoglobin).UninstallString
    & "$to\hemo.exe" open 'data:text/html,<p>still there' | Out-Null
    cmd /c $remove
    want (-not (Test-Path $to) -and -not (Test-Path $link) -and -not (Test-Path $about) -and (path) -eq '%USERPROFILE%\bin' -and (Test-Path $env:LOCALAPPDATA\Hemoglobin)) 'it goes again, and leaves only what it kept for the user'
} finally { if ($args[0] -ne 'stay') { Stop-Process $server } }
