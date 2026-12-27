# Installs the real 0.3.0 by its own install.ps1, saves a password in its window, starts it again, opens tabs, and has it update itself to what lies in
# new.zip beside this file, or without that to itself once more. A server on this machine stands for github.com meanwhile.
$ErrorActionPreference = 'Continue'
$ProgressPreference = 'SilentlyContinue'
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp()
$n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function title($what) { hands wait 300; "$what`: $([Hands]::Title())" }
$probe, $at, $to, $kept = "$PWD\.github\probe", 'C:\fake', "$env:LOCALAPPDATA\Programs\Hemoglobin", "$env:LOCALAPPDATA\Hemoglobin"
mkdir $at -Force | Out-Null
$old, $new = '0.3.0', '0.9.0'
Invoke-WebRequest "https://github.com/G-man3207/Hemoglobin/releases/download/v$old/hemoglobin-windows-x86_64.zip" -OutFile "$at\$old.zip" -UseBasicParsing
Invoke-WebRequest "https://raw.githubusercontent.com/G-man3207/Hemoglobin/v$old/install.ps1" -OutFile "$at\install.ps1" -UseBasicParsing
Copy-Item $(if (Test-Path hemoglobin-windows-x86_64.zip) { 'hemoglobin-windows-x86_64.zip' } else { "$at\$old.zip" }) "$at\$new.zip"
Set-Content "$at\newest" $old -Encoding ascii
# A certificate for both names, from somebody whom this machine trusts from now on.
$ssl = 'C:\Program Files\Git\usr\bin\openssl.exe'
Set-Content "$at\names" "subjectAltName=DNS:github.com,DNS:shop.example`nextendedKeyUsage=serverAuth" -Encoding ascii
Push-Location $at
& $ssl req -x509 -newkey rsa:2048 -nodes -keyout ca.key -out ca.pem -days 30 -subj '/CN=Only for this try' -addext 'basicConstraints=critical,CA:TRUE' -addext 'keyUsage=critical,keyCertSign' 2>&1 | Out-Null
& $ssl req -newkey rsa:2048 -nodes -keyout own.key -out own.csr -subj '/CN=github.com' 2>&1 | Out-Null
& $ssl x509 -req -in own.csr -CA ca.pem -CAkey ca.key -CAcreateserial -out own.pem -days 20 -sha256 -extfile names 2>&1 | Out-Null
Pop-Location
Import-Certificate "$at\ca.pem" -CertStoreLocation Cert:\LocalMachine\Root | Out-Null
$hosts = 'C:\Windows\System32\drivers\etc\hosts'; $was = Get-Content $hosts -Raw
Add-Content $hosts "`r`n127.0.0.1 github.com`r`n127.0.0.1 shop.example"
ipconfig /flushdns | Out-Null
$server = Start-Process python "$probe\server.py $at" -PassThru -WindowStyle Hidden -RedirectStandardError out\server.txt
Start-Sleep 2
$link = "$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"
function start_it { Start-Process $link; foreach ($i in 1..500) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 20 }; Start-Sleep 3 }
function close_it { $r = [Hands]::Place(); hands click ($r.Width - 23) 18; foreach ($i in 1..100) { if (-not (Get-Process Hemoglobin -ErrorAction SilentlyContinue)) { break }; Start-Sleep -Milliseconds 100 }; "closed, left: $(@(Get-Process Hemoglobin -ErrorAction SilentlyContinue).Count)" }
function state($when) {
    "--- $when"
    Get-ChildItem $to | Format-Table Name, Length, LastWriteTime | Out-String
    "hemo says: $(& "$to\hemo.exe" --version)"
    "start menu: $((New-Object -ComObject WScript.Shell).CreateShortcut($link).TargetPath)"
    Get-ChildItem $kept -Recurse -File -ErrorAction SilentlyContinue | Where-Object Name -match 'login|newer|tabs|last|window' | ForEach-Object { "$($_.FullName) $($_.Length)" }
    Get-Process Hemoglobin, hemo -ErrorAction SilentlyContinue | Format-Table Id, Path, StartTime | Out-String -Width 200
}
try {
    & powershell -NoProfile -ExecutionPolicy Bypass -File "$at\install.ps1"
    state 'installed'
    start_it; hands by 1 1
    hands type 'https://shop.example/' key enter wait 2500; shot sign-in; title 'the page to sign in'
    # Tab goes from the page to its first field.
    hands key tab type 'ada' key tab type 'geheim-1' wait 300; title 'filled in by hand'; hands key enter wait 2500; shot offer; title 'signed in'
    . "$probe\places.ps1"
    hands click $save[0] $save[1] wait 1000; shot saved
    close_it; state 'after the first time'
    start_it; hands type 'https://shop.example/' key enter wait 2500; $f = $field; hands click $f[0] $f[1] wait 1000; shot names; hands key down key enter wait 800; title 'after a new start, from the list'; shot filled
    # More tabs, and one with what somebody wrote.
    hands key ctrl+t wait 500 type 'https://shop.example/two' key enter wait 1200 key ctrl+t wait 500 type 'https://shop.example/three' key enter wait 1200; shot tabs
    Set-Content "$at\newest" $new -Encoding ascii
    # It asks when a window begins and every few hours, and when somebody opens "About".
    $r = [Hands]::Place(); hands click ($r.Width - 25) 58 wait 600; shot menu; hands key end key up key enter wait 2500; shot about
    hands key escape wait 300 click ($r.Width - 25) 58 wait 600; shot 'menu-with-update'; hands key end key up key up key enter wait 1000; shot comes
    foreach ($i in 1..60) { if (Get-ChildItem $to -Filter *.old) { break }; Start-Sleep -Milliseconds 500 }; hands wait 2000
    state 'the new one lies there'
    hands click ($r.Width - 25) 58 wait 600; shot 'menu-restart'; hands key end key up key up key enter; foreach ($ms in 300, 1000, 2000, 3000) { Start-Sleep -Milliseconds $ms; shot "again-after-$ms" }; "in front after the restart: $([Hands]::Front())"; [Hands]::Restore(); Start-Sleep 1; title 'after the restart'
    state 'after the update'
    hands key ctrl+1 wait 800; title 'the first tab'; shot first-tab; hands key f5 wait 1500 click $f[0] $f[1] wait 1000; shot 'names-after'; hands key down key enter wait 800; title 'filled in after the update'; shot 'filled-after'
    hands key ctrl+2 wait 600; title 'the second tab'; hands key ctrl+3 wait 600; title 'the third tab'
    close_it; start_it; "in front from the start menu: $([Hands]::Front())"; shot 'from-the-menu'; hands key ctrl+shift+t wait 1500; shot 'reopened'; title 'once more from the start menu'; state 'at the end'; close_it
    Get-Content "$at\log.txt"
} finally {
    [IO.File]::WriteAllText($hosts, $was); Stop-Process $server; Get-Content out\server.txt | Select-Object -Last 5
}
exit 0
