# The proxies of Windows: what it says for each way in which somebody sets them, and what Chrome and Edge make of it.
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
    $null = [Way]::Set(3, $servers, $near, '')
    foreach ($b in @('Chrome', 'C:\Program Files\Google\Chrome\Application\chrome.exe'), @('Edge', 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe')) {
        $from = @(Get-Content $log).Count; $dir = "$env:TEMP\$($b[0])-$(Get-Random)"
        $p = Start-Process $b[1] "--headless=new --user-data-dir=$dir --no-first-run --disable-component-update --disable-background-networking http://127.0.0.1:8765/all.html" -PassThru; Start-Sleep 9
        Get-Process chrome, msedge -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1
        $got = @(Get-Content $log)[$from..100000] | Where-Object { $_ -match 'test|1\d+\.\d+\.\d+\.\d+|printer|localhost|fd00' }
        "$name, $($b[0]) $((Get-Item $b[1]).VersionInfo.ProductVersion):"; "    by a proxy: $(($got | Sort-Object -Unique) -join '; ')"
    }
}
"--- which addresses browsers send to the proxy, with '$near'"; "asked: $($all -join ' ')"
who_asks 'one for all' '127.0.0.1:3128'
who_asks 'each its own' 'http=127.0.0.1:3128;https=127.0.0.1:3129'
who_asks 'only for http' 'http=127.0.0.1:3128'
who_asks 'socks' 'socks=127.0.0.1:1080'
who_asks 'http and socks' 'http=127.0.0.1:3128;socks=127.0.0.1:1080'
none; Stop-Process $proxy, $server -Force
exit 0
