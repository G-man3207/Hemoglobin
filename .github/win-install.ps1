# Installs the zip of this folder the way people do it with the newest release, once more while it runs, and looks at what that leaves behind.
$ErrorActionPreference = 'Stop'
$at, $to = 'http://127.0.0.1:8766', "$env:LOCALAPPDATA\Programs\Hemoglobin"
function want($is, $what) { if (-not $is) { throw "wrong: $what" }; "ok: $what" }
function path { (Get-Item HKCU:\Environment).GetValue('Path', '', 'DoNotExpandEnvironmentNames') }
mkdir web -Force | Out-Null
(Get-Content install.ps1 -Raw).Replace('https://github.com/G-man3207/Hemoglobin/releases/latest/download', $at) | Set-Content web\install.ps1
Copy-Item hemoglobin-windows-x86_64.zip web
$server = Start-Process python "-m http.server 8766 --bind 127.0.0.1 --directory web" -PassThru -WindowStyle Hidden
Start-Sleep 2
try {
    Set-ItemProperty HKCU:\Environment Path '%USERPROFILE%\bin' -Type ExpandString
    $said = powershell -NoProfile -Command "irm $at/install.ps1 | iex; 'then: ' + (hemo --version); (Get-Variable to, new, path -ErrorAction SilentlyContinue).Count" | Out-String
    $said
    want ($said -match 'hemo \S+ is in ' -and $said -match 'in your PATH now' -and $said -match 'then: hemo ' -and $said -match '(?m)^0\s*$') 'it installs with Windows PowerShell, runs at once by its name, and leaves nothing else there'
    want ((path) -eq "%USERPROFILE%\bin;$to") 'its folder is in the PATH, and the rest of that stays as it was'

    & "$to\hemo.exe" open 'data:text/html,<p>before'
    # Another one by its size, so that nobody takes the one for the other.
    Expand-Archive web\hemoglobin-windows-x86_64.zip next
    $f = [IO.File]::Open("$PWD\next\hemo.exe", 'Append'); $f.WriteByte(0); $f.Close()
    Compress-Archive next\* web\hemoglobin-windows-x86_64.zip -Force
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
    want (-not (Get-ChildItem $to | Where-Object Name -notin hemo.exe, LICENSE, UNICODE-LICENSE.txt, HYPHENS-LICENSE.txt)) 'nothing old stays behind'

    # Some program that opens no page: the one that is there stays.
    Copy-Item C:\Windows\System32\where.exe next\hemo.exe -Force
    Compress-Archive next\* web\hemoglobin-windows-x86_64.zip -Force
    $ErrorActionPreference = 'Continue'
    $said = powershell -NoProfile -Command "irm $at/install.ps1 | iex" 2>&1 | Out-String
    $said
    want ($LASTEXITCODE -ne 0 -and $said -match 'does not run here' -and (Get-ChildItem $to).Count -eq 4 -and (& "$to\hemo.exe" --version) -match '^hemo') "what doesn't run doesn't come"
    Copy-Item hemoglobin-windows-x86_64.zip web -Force
} finally { if ($args[0] -ne 'stay') { Stop-Process $server } }
