# The proxies of Windows: what it says for each way in which somebody sets them, what Chrome, Edge and the build in next/ make of the exceptions, and whether that one
# gets out at all where a firewall lets nobody out but by the proxy, as in a company.
mkdir out -Force | Out-Null
Add-Type -Path .github\probe\way.cs
$K = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
function kept { $r = Get-ItemProperty $K; "    registry: ProxyEnable=$($r.ProxyEnable) ProxyServer='$($r.ProxyServer)' ProxyOverride='$($r.ProxyOverride)' AutoConfigURL='$($r.AutoConfigURL)'" }
function none { foreach ($n in 'ProxyServer', 'ProxyOverride', 'AutoConfigURL') { Remove-ItemProperty $K $n -ErrorAction SilentlyContinue }; Set-ItemProperty $K ProxyEnable 0; $null = [Way]::Set(9, '', '', '') }
"--- as it is"; [Way]::Says(); [Way]::Says(); [Way]::Says(); kept
"--- only written into the registry, as scripts of companies do"
Set-ItemProperty $K ProxyServer '127.0.0.1:3128'; Set-ItemProperty $K ProxyOverride '*.corp.test;<local>'; Set-ItemProperty $K ProxyEnable 1 -Type DWord; [Way]::Says(); [Way]::Says()
Set-ItemProperty $K ProxyEnable 0; "off: $([Way]::Says())"
Set-ItemProperty $K AutoConfigURL 'http://127.0.0.1:8767/proxy.pac'; "a script: $([Way]::Says())"
none; "none: $([Way]::Says())"
"--- as the settings of Windows do it"
foreach ($x in @(3, '127.0.0.1:3128', '*.corp.test;10.*;<local>', ''), @(3, 'http=127.0.0.1:3128;https=127.0.0.1:3129;socks=127.0.0.1:1080', 'a.test b.test', ''), @(5, '', '', 'http://127.0.0.1:8767/proxy.pac'), @(15, 'http://127.0.0.1:3128', '', 'http://127.0.0.1:8767/proxy.pac'), @(1, '127.0.0.1:3128', '', 'http://127.0.0.1:8767/proxy.pac'), @(9, '', '', '')) { "$([Way]::Set($x[0], $x[1], $x[2], $x[3])) $($x -join ' | ')"; "    $([Way]::Says())"; kept }
"--- the same for all users of the computer, by a policy"
$P = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\CurrentVersion\Internet Settings'; $M = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Internet Settings'
New-Item $P -Force | Out-Null; Set-ItemProperty $P ProxySettingsPerUser 0 -Type DWord; Set-ItemProperty $M ProxyEnable 1 -Type DWord; Set-ItemProperty $M ProxyServer 'machine.test:80'; [Way]::Says()
Remove-ItemProperty $P ProxySettingsPerUser; Remove-ItemProperty $M ProxyEnable; Remove-ItemProperty $M ProxyServer; [Way]::Says()
$log = "$PWD\out\proxy.txt"; '' | Set-Content $log -Encoding ascii
$proxy = Start-Process python "`"$PWD\.github\probe\proxy.py`" `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
"--- a script that picks one, run by Windows"
foreach ($u in 'http://a.test/', 'https://a.test/', 'http://two.test/', 'http://x.direct.test/', 'http://a.test/again') { [Way]::For($u, 'http://127.0.0.1:8767/proxy.pac') }
"looked for in the network: $([Way]::For('http://a.test/', $null))"; "once more: $([Way]::For('http://a.test/', $null))"
"asked for: $((Get-Content $log | Where-Object { $_ }) -join '; ')"
mkdir site -Force | Out-Null
$all = 'http://corp.test/', 'http://a.corp.test/', 'http://notcorp.test/', 'http://star.test/', 'http://x.star.test/', 'http://dot.test/', 'http://x.dot.test/', 'http://10.1.2.3/', 'http://10.1.2.3:81/', 'http://11.1.2.3/', 'http://192.168.7.9/', 'http://172.16.0.5/', 'http://172.17.0.5/', 'http://printer/', 'http://port.test/', 'http://port.test:8080/', 'http://xmidx.test/', 'http://scheme.test/', 'https://scheme.test/', 'http://upper.test/', 'http://space.test/', 'http://169.254.7.7/', 'http://127.0.0.1:9/', 'http://localhost:9/', 'http://x.localhost:9/', 'http://[fd00::1]/', 'https://plain.test/', 'http://plain.test/'
$near = 'corp.test;*.star.test;.dot.test;10.*;192.168.*;172.16.0.0/12;port.test:8080;*mid*;https://scheme.test;UPPER.test;<local> space.test'
$images = ($all | ForEach-Object { '<img src="' + $_ + '">' }) -join ''; "<!doctype html><title>all</title>$images" | Set-Content site\all.html -Encoding ascii
$server = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory site' -PassThru -WindowStyle Hidden; Start-Sleep 1
function who_asks($name, $servers) {
    $set = [Way]::Set(3, $servers, $near, ''); $says = [Way]::Says(); "$name`: $set, $says"; if ($set -ne 'set' -or $says -notmatch [regex]::Escape($servers)) { '    NOT TRIED: Windows did not take it'; return }
    foreach ($b in @('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe')) {
        $from = @(Get-Content $log).Count; $dir = "$env:TEMP\$($b[0])-$(Get-Random)"
        $p = Start-Process $b[1] '--headless=new', "--user-data-dir=$dir", '--no-first-run', '--disable-component-update', '--enable-logging=stderr', '--dump-dom', '--timeout=9000', 'http://127.0.0.1:8765/all.html' -PassThru -RedirectStandardOutput "out\$($b[0]).html" -RedirectStandardError "out\$($b[0]).txt"
        if (-not $p.WaitForExit(20000)) { '    (it had to be ended)' }; Get-Process chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
        $got = @(Get-Content $log) | Select-Object -Skip $from | Where-Object { $_ -match 'test|1\d+\.\d+\.\d+\.\d+|printer|localhost|fd00' }
        "$name, $($b[0]) $((Get-Item $b[1]).VersionInfo.ProductVersion), a page of $((Get-Item "out\$($b[0]).html").Length) bytes:"; "    by a proxy: $(($got | Sort-Object -Unique) -join '; ')"
    }
}
"--- which exceptions the settings of Windows take, each alone"
foreach ($x in 'corp.test', '*.star.test', '.dot.test', '10.*', '192.168.*', '172.16.0.0/12', 'port.test:8080', '*mid*', 'https://scheme.test', 'UPPER.test', '<local>', '<-loopback>', 'space.test tab.test', '*') { $set = [Way]::Set(3, '127.0.0.1:3128', $x, ''); "    '$x': $set, $([Way]::Says())"; none }
"  and what stands in the registry without being asked"
Set-ItemProperty $K ProxyServer '127.0.0.1:3128'; Set-ItemProperty $K ProxyOverride $near; Set-ItemProperty $K ProxyEnable 1 -Type DWord; "    $([Way]::Says())"; none
$near = 'corp.test;*.star.test;10.*;192.168.*;port.test:8080;*mid*;UPPER.test;<local> space.test'
$ours = "$PWD\hemo.exe"; $zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1
if ($zip) { & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(& $ours --version)" }
function log_from { $script:from = @(Get-Content $log).Count }
function log_since { (@(Get-Content $log) | Select-Object -Skip $from | Sort-Object -Unique) -join '; ' }
function who_asks($name, $servers, $near, [switch]$written) {
    if ($written) { none; Set-ItemProperty $K ProxyServer $servers; Set-ItemProperty $K ProxyOverride $near; Set-ItemProperty $K ProxyEnable 1 -Type DWord; $set = 'written' } else { $set = [Way]::Set(3, $servers, $near, '') }
    $says = [Way]::Says(); "$name`: $set, $says"; if ($says -notmatch [regex]::Escape($servers)) { '    NOT TRIED: Windows did not take it'; return }
    foreach ($b in @('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'), @('ours', $ours)) {
        if (-not (Test-Path $b[1])) { continue }; log_from; $dir = "$env:TEMP\$($b[0])-$(Get-Random)"
        if ($b[0] -eq 'ours') { & $ours --session who open http://127.0.0.1:8765/all.html | Out-Null; Start-Sleep 6; & $ours --session who quit | Out-Null }
        else {
            $p = Start-Process $b[1] '--headless=new', "--user-data-dir=$dir", '--no-first-run', '--disable-component-update', '--dump-dom', '--timeout=9000', 'http://127.0.0.1:8765/all.html' -PassThru -RedirectStandardOutput "out\$($b[0]).html" -RedirectStandardError "out\$($b[0]).txt"
            if (-not $p.WaitForExit(20000)) { '    (it had to be ended)' }; Get-Process chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
        }
        $got = (log_since) -split '; ' | Where-Object { $_ -match 'test|1\d+\.\d+\.\d+\.\d+|printer|localhost|fd00|SOCKS' -and $_ -notmatch 'google|gvt1|SOCKS4 040101bb' } | ForEach-Object { $_ -replace '^(\d+) (GET|CONNECT|SOCKS5) (http://)?([^/ ]*)/?.*', '$4>$1' }
        "    $($b[0].PadRight(6)) by a proxy: $(($got | Sort-Object -Unique) -join ' ')"
    }
}
"--- which addresses browsers send to the proxy"; "asked: $($all -join ' ')"
$usual = 'corp.test;*.star.test;10.*;192.168.*;port.test:8080;*mid*;UPPER.test;<local> space.test'
who_asks 'one for all' '127.0.0.1:3128' $usual
who_asks 'each its own' 'http=127.0.0.1:3128;https=127.0.0.1:3129' $usual
who_asks 'only for http' 'http=127.0.0.1:3128' $usual
who_asks 'socks' 'socks=127.0.0.1:1080' $usual
who_asks 'exceptions that only the registry takes' '127.0.0.1:3128' '.dot.test;172.16.0.0/12;https://scheme.test;http://plain.test;[fd00::1]' -written
who_asks 'none of the names' '127.0.0.1:3128' '' -written
none
if ($zip) {
    "--- a company: nobody gets out but by the proxy"
    $page = 'https://example.com/'
    function ask($what, $url = $page) { log_from; $t = Get-Date; $said = (& $ours --session firm open $url 2>&1 | Out-String).Trim() -replace '\s+', ' '; "  $what`: $($said.Substring(0, [Math]::Min(520, $said.Length))) [$([int]((Get-Date) - $t).TotalMilliseconds) ms; proxy: $(log_since)]" }
    ask 'before the firewall'
    $rule = New-NetFirewallRule -DisplayName 'Nobody gets out' -Direction Outbound -Program $ours -Action Block -Profile Any; Start-Sleep 2
    & $ours --session firm quit | Out-Null
    ask 'no proxy is set'
    Set-ItemProperty $K ProxyServer '127.0.0.1:3128'; Set-ItemProperty $K ProxyEnable 1 -Type DWord; Start-Sleep 4; ask 'now one is, and the browser goes on running'
    ask 'http' 'http://neverssl.com/'
    ask 'a server of its own on this computer' 'http://127.0.0.1:8765/'
    $null = [Way]::Set(3, 'http=127.0.0.1:3128;https=127.0.0.1:3129', '', ''); Start-Sleep 4; ask 'https has another one' 'https://www.iana.org/'
    $null = [Way]::Set(3, 'socks=127.0.0.1:1080', '', ''); Start-Sleep 4; ask 'SOCKS' 'https://www.gnu.org/'
    $null = [Way]::Set(3, '127.0.0.1:3130', '', ''); Start-Sleep 4; ask 'one that wants to know who is signed in' 'https://www.kernel.org/'
    $null = [Way]::Set(3, '127.0.0.1:9', '', ''); Start-Sleep 4; ask 'one that is gone' 'https://www.debian.org/'
    none; Start-Sleep 4; ask 'none again' 'https://www.python.org/'
    $null = [Way]::Set(5, '', '', 'http://127.0.0.1:8767/proxy.pac'); Start-Sleep 4; ask 'only a script'; ask 'only a script, and this computer' 'http://127.0.0.1:9/'
    & $ours --session firm quit | Out-Null
    $env:HTTPS_PROXY = 'http://127.0.0.1:3129'; $null = [Way]::Set(3, '127.0.0.1:3128', '', ''); ask 'the environment names another one'; & $ours --session firm quit | Out-Null; Remove-Item Env:HTTPS_PROXY
    "--- the same in a window, whose four tabs all begin at once"
    Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
    log_from; $w = Start-Process $ours 'https://example.com/ https://example.org/ https://example.net/ https://www.iana.org/' -PassThru -NoNewWindow; Start-Sleep 9; "  title: $([Hands]::Title()), proxy: $(log_since)"; [Hands]::Shot("$PWD\out\by-proxy.png")
    $null = [Way]::Set(5, '', '', 'http://proxy.corp.test/proxy.pac'); Start-Sleep 4; [Hands]::Do(@('key', 'ctrl+t', 'wait', '500', 'type', 'www.kernel.org', 'key', 'enter', 'wait', '4000')); "  title: $([Hands]::Title())"; [Hands]::Shot("$PWD\out\by-script.png")
    $r = [Hands]::Place(); [Hands]::Do(@('click', ($r.Width - 23), 18, 'wait', 2000)); Stop-Process $w -Force -ErrorAction SilentlyContinue
    Remove-NetFirewallRule -DisplayName 'Nobody gets out'
}
none; Stop-Process $proxy, $server -Force
exit 0
