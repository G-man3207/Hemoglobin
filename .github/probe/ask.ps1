# What people on Windows meet first: somebody with an umlaut and a space in their name puts ours in by its public line, on a German or a Swedish Windows as far as there is one,
# opens it, downloads, prints; then links and files of other programs open in it, set by hand in the settings; and what Windows says to a file that came by a browser.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms, UIAutomationClient, UIAutomationTypes
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
function part($name) { -not $env:ONLY -or $env:ONLY -match $name }
$log = "$PWD\out\said.txt"; '' | Set-Content $log -Encoding utf8
Copy-Item .github\probe\first.html ".github\probe\Gr$([char]0xFC)$([char]0xDF)e an $([char]0xC5)sa.txt" -ErrorAction SilentlyContinue
$server = Start-Process python ".github\probe\serve.py `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
function said { $script:from = if ($script:from) { $script:from } else { 0 }; $all = @(Get-Content $log -Encoding utf8); $all | Select-Object -Skip $from | Where-Object { $_ } | ForEach-Object { "      $_" }; $script:from = $all.Count }
$A = [System.Windows.Automation.AutomationElement]; $S = [System.Windows.Automation.TreeScope]; $any = [System.Windows.Automation.Condition]::TrueCondition
# All that has a name in a window, or what matches.
function look($window, $name, $kinds) { foreach ($w in $A::RootElement.FindAll($S::Children, $any)) { if ($w.Current.Name -notmatch $window) { continue }; foreach ($e in $w.FindAll($S::Descendants, $any)) { if ($e.Current.Name -and $e.Current.Name -match $name -and (-not $kinds -or $e.Current.ControlType.ProgrammaticName -match $kinds)) { $e } } } }
function press($e) { foreach ($p in $e.GetSupportedPatterns()) { if ($p.ProgrammaticName -match '^Invoke') { $e.GetCurrentPattern($p).Invoke(); return }; if ($p.ProgrammaticName -match '^SelectionItem') { $e.GetCurrentPattern($p).Select(); return } } }

if (part Names) {
    "languages of this Windows: $((Get-Command Install-Language -ErrorAction SilentlyContinue).Source) $((Get-UICulture).Name) $(((Get-WinUserLanguageList) | ForEach-Object LanguageTag) -join ',')"
    $people = @(@("J$([char]0xFC)rgen M$([char]0xFC)ller", 'de-DE', 94), @("$([char]0xC5)sa $([char]0xD6)berg", 'sv-SE', 221))
    $word = ConvertTo-SecureString "Aa1!$(New-Guid)" -AsPlainText -Force
    mkdir C:\Users\Public\try -Force | Out-Null; $k = 0
    foreach ($who in $people) {
        $k++; "=== $($who[1])"
        if (Get-Command Install-Language -ErrorAction SilentlyContinue) {
            $t = Get-Date; $j = Start-Job { param($l) Install-Language $l } -ArgumentList $who[1]; $j | Wait-Job -Timeout 200 | Out-Null
            "language: $($j.State) after $([int]((Get-Date) - $t).TotalSeconds) s, $((Receive-Job $j 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; if ($j.State -ne 'Completed') { Stop-Job $j }
        }
        New-LocalUser $who[0] -Password $word | Out-Null; Add-LocalGroupMember -SID S-1-5-32-545 -Member $who[0] -ErrorAction SilentlyContinue
        @"
Set-Culture $($who[1]); Set-WinUserLanguageList $($who[1]) -Force; Set-WinHomeLocation $($who[2]); Set-WinUILanguageOverride $($who[1])
powershell -NoProfile -Command {
"`$env:USERNAME, `$env:LOCALAPPDATA, `$env:TEMP, `$((Get-Culture).Name) `$((Get-UICulture).Name)"
irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex
"by its name: `$(hemo --version)"
`$link = "`$([Environment]::GetFolderPath('Programs'))\Hemoglobin.lnk"; "link: `$(Test-Path `$link)"
hemo --once open 'http://127.0.0.1:8765/first.html#agent' | Select-Object -First 3
'start' | Set-Content C:\Users\Public\try\there$k
Start-Process `$link
while (-not (Test-Path C:\Users\Public\try\go$k)) { Start-Sleep 1 }
Get-ChildItem "`$env:USERPROFILE\Downloads", "`$env:LOCALAPPDATA\Programs\Hemoglobin", "`$env:LOCALAPPDATA\Hemoglobin" | Format-Table Name, Length | Out-String
`$remove = (Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\Hemoglobin).UninstallString; "remove: `$remove"
cmd /c `$remove; "gone: `$(-not (Test-Path `$env:LOCALAPPDATA\Programs\Hemoglobin)) `$(-not (Test-Path `$link)), kept: `$(Test-Path `$env:LOCALAPPDATA\Hemoglobin)"
}
"@ | Set-Content C:\Users\Public\try\try$k.ps1 -Encoding utf8
        icacls C:\Users\Public\try /grant '*S-1-1-0:(OI)(CI)F' | Out-Null
        $run = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File C:\Users\Public\try\try$k.ps1" -Credential ([PSCredential]::new($who[0], $word)) -LoadUserProfile -WorkingDirectory C:\Users\Public -RedirectStandardOutput "$PWD\out\user$k.txt" -RedirectStandardError "$PWD\out\user$k-errors.txt" -PassThru
        foreach ($i in 1..120) { if (Test-Path C:\Users\Public\try\there$k) { break }; Start-Sleep 1 }; "ready to start after $i s"
        foreach ($i in 1..200) { if ([Hands]::Find('Hemoglobin')) { break }; Start-Sleep -Milliseconds 100 }; "its window after $(100 * $i) ms"; Start-Sleep 4; shot "user$k-start"; hands click 500 400 wait 300
        hands key ctrl+l wait 300 type '127.0.0.1:8765/first.html?window' key enter wait 2500; "title: $([Hands]::Title())"; shot "user$k-page"
        hands key tab wait 200 key enter wait 2500; shot "user$k-download"; hands key ctrl+p wait 2500; shot "user$k-print"; hands key escape wait 700; hands key ctrl+o wait 2500; shot "user$k-open"; hands key escape wait 700
        hands key ctrl+n wait 1500; "titles: $([Hands]::Title())"; hands key alt+f4 wait 800 key alt+f4 wait 2500; '' | Set-Content C:\Users\Public\try\go$k
        $run.WaitForExit(60000) | Out-Null; Get-Content "$PWD\out\user$k.txt", "$PWD\out\user$k-errors.txt" -Encoding oem | Where-Object { $_.Trim() }; said
        Get-Process Hemoglobin, hemo -ErrorAction SilentlyContinue | Stop-Process -Force
    }
}
if (part Usual) {
    '=== the usual browser'; irm https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.ps1 | iex
    function choice { 'https', 'http' | ForEach-Object { $k = "HKCU:\Software\Microsoft\Windows\Shell\Associations\UrlAssociations\$_"; "  ${_}: $((Get-ItemProperty "$k\UserChoice" -ErrorAction SilentlyContinue).ProgId) $((Get-ItemProperty "$k\UserChoiceLatest\ProgId" -ErrorAction SilentlyContinue).ProgId)" }; "  .html: $((Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\FileExts\.html\UserChoice' -ErrorAction SilentlyContinue).ProgId)" }
    choice; Start-Process 'ms-settings:defaultapps?registeredAppUser=Hemoglobin'; Start-Sleep 7; shot settings
    "  in there: $((look 'Settings' '.' | ForEach-Object { "$($_.Current.ControlType.ProgrammaticName -replace '.*\.')=$($_.Current.Name)" } | Select-Object -First 60) -join '; ')"
    $it = look 'Settings' '^Set default|^Make Hemoglobin your default' 'Button' | Select-Object -First 1
    if ($it) { press $it; Start-Sleep 3 } else {
        # The older settings: "Web browser", and then a list.
        $it = look 'Settings' 'Web browser' 'Button|ListItem' | Select-Object -Last 1; if ($it) { "  presses $($it.Current.Name)"; press $it; Start-Sleep 3; shot settings-list; "  offers: $((look '.' 'Hemoglobin|Google Chrome|Microsoft Edge|Firefox' | ForEach-Object { "$($_.Current.ControlType.ProgrammaticName -replace '.*\.')=$($_.Current.Name)" }) -join '; ')"; $x = look '.' '^Hemoglobin' 'ListItem|Button' | Select-Object -First 1; if ($x) { press $x; Start-Sleep 3 } }
    }
    shot settings-after; choice; Get-Process SystemSettings, ApplicationFrameHost -ErrorAction SilentlyContinue | Stop-Process -Force
    foreach ($a in 'http://127.0.0.1:8765/first.html?a=1&b=%20x#frag%C3%A9', 'http://127.0.0.1:8765/first.html?second') { Start-Process $a; Start-Sleep 5; "  $a -> $([Hands]::Front())" }; shot links; said
    Set-Content "$env:USERPROFILE\Desktop\Seite & Co.html" '<title>From the desk</title>x'; Start-Process "$env:USERPROFILE\Desktop\Seite & Co.html"; Start-Sleep 4; "  a file: $([Hands]::Front())"; shot file
    Get-Process Hemoglobin, hemo -ErrorAction SilentlyContinue | Stop-Process -Force
}
if (part Marked) {
    '=== a file that came by a browser'; Invoke-WebRequest https://github.com/G-man3207/Hemoglobin/releases/latest/download/hemoglobin-windows-x86_64.zip -OutFile "$env:USERPROFILE\Downloads\h.zip" -UseBasicParsing
    Set-Content "$env:USERPROFILE\Downloads\h.zip" -Stream Zone.Identifier "[ZoneTransfer]`r`nZoneId=3`r`nReferrerUrl=https://github.com/`r`nHostUrl=https://github.com/x.zip"
    mkdir "$env:USERPROFILE\Downloads\h" -Force | Out-Null; $sh = New-Object -ComObject Shell.Application; $sh.NameSpace("$env:USERPROFILE\Downloads\h").CopyHere($sh.NameSpace("$env:USERPROFILE\Downloads\h.zip").Items(), 0x14); Start-Sleep 5
    Get-ChildItem "$env:USERPROFILE\Downloads\h" | ForEach-Object { "  $($_.Name) $($_.Length) mark: $((Get-Item $_.FullName -Stream Zone.Identifier -ErrorAction SilentlyContinue) -ne $null)" }
    "  asks: $((Get-ItemProperty HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer -ErrorAction SilentlyContinue).SmartScreenEnabled)"; Start-Process explorer "`"$env:USERPROFILE\Downloads\h\hemo.exe`""; Start-Sleep 6; shot marked; "  in front: $([Hands]::Front())"
    "  words: $((look 'SmartScreen|protected|Open File|Security' '.' | ForEach-Object { $_.Current.Name }) -join ' / ')"
}
Stop-Process $server -Force -ErrorAction SilentlyContinue
exit 0
