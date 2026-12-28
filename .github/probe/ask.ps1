# Whether servers and proxies of a company hear from Windows who somebody is: Negotiate and NTLM, by itself and by a typed name, over TLS with the binding to the certificate, and who must not hear it. curl of Windows and Edge beside it.
mkdir out -Force | Out-Null
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms
Add-Type 'using System; using System.Runtime.InteropServices; public static class Net { [DllImport("wininet")] public static extern bool InternetSetOptionW(IntPtr h, int what, IntPtr with, int bytes); public static void Changed() { InternetSetOptionW(IntPtr.Zero, 39, IntPtr.Zero, 0); InternetSetOptionW(IntPtr.Zero, 37, IntPtr.Zero, 0); } }'
[Hands]::Sharp(); $n = 0
function shot($name) { $script:n++; [Hands]::Shot("$PWD\out\$('{0:00}' -f $script:n)-$name.png") }
function hands { [Hands]::Do(@($args | ForEach-Object { $_ })) }
$zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip | Select-Object -First 1; & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(& .\hemo.exe --version), $((Get-CimInstance Win32_OperatingSystem).Caption)"
$P = "$PWD\.github\probe"; $seen = "$PWD\out\site.txt"; $gates = "$PWD\out\gate.txt"; '' | Set-Content $seen; '' | Set-Content $gates
# The names of the company lead to this computer, which otherwise believes nobody who comes from itself by another name.
"`r`n127.0.0.1 wiki.corp.test`r`n127.0.0.1 rule.corp.test`r`n127.0.0.1 wiki`r`n127.0.0.1 far.test`r`n" | Add-Content "$env:SystemRoot\System32\drivers\etc\hosts"
$L = 'HKLM:\SYSTEM\CurrentControlSet\Control\Lsa'; Set-ItemProperty $L DisableLoopbackCheck 1 -Type DWord; Set-ItemProperty "$L\MSV1_0" BackConnectionHostNames ([string[]]('wiki.corp.test', 'rule.corp.test', 'wiki', 'far.test')) -Type MultiString
net user anna 'Secret-12345' /add 2>&1 | Out-Null
# A root of the company and a certificate by it.
$ca = New-SelfSignedCertificate -Type Custom -Subject 'CN=Root of the company' -KeyUsage CertSign, CRLSign, DigitalSignature -KeyExportPolicy Exportable -CertStoreLocation Cert:\LocalMachine\My -TextExtension '2.5.29.19={critical}{text}ca=1'
$store = New-Object System.Security.Cryptography.X509Certificates.X509Store 'Root', 'LocalMachine'; $store.Open('ReadWrite'); $store.Add($ca); $store.Close()
$leaf = New-SelfSignedCertificate -DnsName wiki.corp.test, wiki -Signer $ca -HashAlgorithm SHA384 -CertStoreLocation Cert:\LocalMachine\My
netsh http add sslcert ipport=0.0.0.0:8443 certhash=$($leaf.Thumbprint) "appid={5b0c4f43-4b36-4d1f-9d54-7f6f1d5f0a11}" certstorename=MY 2>&1 | Out-Null
foreach ($x in @('http://+:8181/', '', ''), @('http://+:8182/', '', '1'), @('https://+:8443/', '1', '')) { Start-Process powershell "-NoProfile -File `"$P\site.ps1`" `"$seen`" $($x[0]) `"$($x[1])`" `"$($x[2])`"" -WindowStyle Hidden -RedirectStandardError "out\site-$($x[0] -replace '\W', '').txt" }
foreach ($x in @(3128, 'Negotiate,NTLM', ''), @(3129, 'NTLM', '1'), @(3130, 'Negotiate,NTLM,Basic', '1')) { Start-Process pwsh "-NoProfile -File `"$P\gate.ps1`" `"$gates`" $($x[0]) $($x[1]) $($x[2])" -WindowStyle Hidden -RedirectStandardError "out\gate-$($x[0]).txt" }
$ok = 0; foreach ($i in 1..100) { $ok = @(Select-String -Path $seen, $gates -Pattern 'listens').Count; if ($ok -eq 6) { break }; Start-Sleep 1 }; "$ok of 6 listen after $i s"; if ($ok -lt 6) { Get-Content $seen, $gates; Get-ChildItem out\site-*.txt, out\gate-*.txt | Where-Object Length | ForEach-Object { "$($_.Name): $((Get-Content $_ -Raw) -replace '(?s)^(.{0,600}).*', '$1')" } }
function mark { $script:a = @(Get-Content $seen).Count; $script:b = @(Get-Content $gates).Count }
function heard { Start-Sleep -Milliseconds 400; $x = @(Get-Content $seen | Select-Object -Skip $script:a) + @(Get-Content $gates | Select-Object -Skip $script:b); $x = $x | Where-Object { $_ -notmatch 'gvt1|google|microsoft|windowsupdate|msn|bing|edge' }; if ($x.Count -gt 14) { ($x | Select-Object -First 8) + "... $($x.Count) lines" + ($x | Select-Object -Last 4) } else { $x } }
function tell { heard | ForEach-Object { "      $_" } }
'=== curl of Windows, as whom it runs'
foreach ($u in 'http://localhost:8181/', 'http://wiki.corp.test:8181/', 'http://wiki.corp.test:8181/ntlm', 'https://wiki.corp.test:8443/') { foreach ($how in '--negotiate') { mark; "  $how $u`: $(curl.exe -s -m 20 --ssl-no-revoke $how -u : -o NUL -w '%{http_code}' $u)"; tell } }
$I = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'; $M = "$I\ZoneMap"
function ours($url, $more) { $null = Start-Process .\hemo.exe (@($more) + $url | Where-Object { $_ }) ; foreach ($i in 1..60) { if ([Hands]::Title()) { break }; Start-Sleep -Milliseconds 200 }; Start-Sleep 3; [Hands]::Restore(); hands wait 700 }
function gone { Get-Process hemo -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 1; [Hands].GetField('last', 'NonPublic,Static').SetValue($null, [IntPtr]::Zero) }
function go($url) { hands key ctrl+l wait 300 text $url key enter wait 2500 }
function title { [Hands]::Title() }
New-Item "$M\Domains\corp.test\wiki" -Force | Out-Null; Set-ItemProperty "$M\Domains\corp.test\wiki" http 1 -Type DWord; Set-ItemProperty "$M\Domains\corp.test\wiki" https 1 -Type DWord
'=== the window: a server that the lists of Windows put into the intranet'
mark; ours 'http://wiki.corp.test:8181/'; "  Negotiate: $(title)"; tell; shot 'negotiate'
mark; go 'http://wiki.corp.test:8181/ntlm'; "  NTLM: $(title)"; tell
mark; go 'http://wiki.corp.test:8181/both'; "  with Basic: $(title)"; tell
mark; go 'https://wiki.corp.test:8443/'; "  TLS, tied to the certificate: $(title)"; tell; shot 'tls'
mark; go 'http://wiki.corp.test:8181/page'; hands wait 3000; "  a page with many requests: $(title)"; tell
mark; go 'https://wiki.corp.test:8443/page'; hands wait 3000; "  the same over TLS: $(title)"; tell
mark; go 'http://wiki.corp.test:8182/page'; hands wait 5000; "  a server that wants to hear it each time: $(title)"; tell
'=== who must not hear it by itself'
mark; go 'http://far.test:8181/'; "  not in the intranet: $(title)"; tell; shot 'asks'
hands type anna key tab type 'Secret-12345' key enter wait 3000; "  after a name was typed: $(title)"; tell; shot 'typed'
mark; go 'http://far.test:8181/ntlm'; "  the same server, another page: $(title)"; tell
Set-Content out\frame.html '<!doctype html><title>frames</title><iframe src="http://wiki.corp.test:8181/framed" width=500 height=300></iframe><img src="http://wiki.corp.test:8181/pic"><script>fetch("http://wiki.corp.test:8181/other", { mode: "no-cors", credentials: "include" })</script>'
$web = Start-Process python '-m http.server 8765 --bind 127.0.0.1 --directory out' -PassThru -WindowStyle Hidden; Start-Sleep 2
mark; go 'http://127.0.0.1:8765/frame.html'; hands wait 1500; "  in the page of another website: $(title)"; tell; shot 'framed'
gone; mark; ours 'http://wiki.corp.test:8181/' '--private'; "  a private window: $(title)"; tell; shot 'private'; gone
mark; "  an agent: $((& .\hemo.exe --session firm open http://wiki.corp.test:8181/ 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; tell
mark; "  with a name: $((& .\hemo.exe --session firm login anna Secret-12345 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; "  $((& .\hemo.exe --session firm open http://wiki.corp.test:8181/ntlm 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; tell; & .\hemo.exe --session firm quit | Out-Null
'=== a script that sends everything directly, by which Windows counts the internet as intranet'
Set-Content out\all.pac 'function FindProxyForURL(url, host) { return "DIRECT" }' -Encoding ascii
Set-ItemProperty $I AutoConfigURL 'http://127.0.0.1:8765/all.pac'; [Net]::Changed(); Start-Sleep 2
$edge = 'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe'
function by_edge($url) { $o = "$PWD\out\edge.txt"; $null = Start-Process $edge "--headless=new --disable-gpu --user-data-dir=$env:TEMP\e$(Get-Random) --no-first-run --dump-dom $url" -RedirectStandardOutput $o -PassThru -Wait; $t = Get-Content $o -Raw; if ($t -match '<title>([^<]*)') { $Matches[1] } else { "$t".Substring(0, [Math]::Min(80, "$t".Length)) } }
mark; ours 'http://far.test:8181/'; "  ours: $(title)"; tell; mark; "  Edge: $(by_edge 'http://far.test:8181/')"; tell
if ($env:OLDER -or (Get-CimInstance Win32_OperatingSystem).Caption -match '2022') {
  $nets = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\NetworkList\Profiles'; Get-ChildItem $nets | ForEach-Object { Set-ItemProperty $_.PSPath Category 2 -Type DWord }; "  the network is that of the company now: $((Get-NetConnectionProfile).NetworkCategory)"
  mark; go 'http://far.test:8181/again'; "  ours: $(title)"; tell; mark; go 'http://wiki:8181/'; "  a name without a dot: $(title)"; tell; Get-ChildItem $nets | ForEach-Object { Set-ItemProperty $_.PSPath Category 0 -Type DWord }
}
gone; Remove-ItemProperty $I AutoConfigURL
'=== proxies'
function proxy($port) { Set-ItemProperty $I ProxyEnable 1; Set-ItemProperty $I ProxyServer "127.0.0.1:$port"; Set-ItemProperty $I ProxyOverride '*.corp.test'; [Net]::Changed(); Start-Sleep 1 }
foreach ($p in 3128, 3129, 3130) { proxy $p; mark; ours 'https://example.com/'; "  $p, https: $(title)"; tell; mark; go 'http://neverssl.com/'; "  $p, http: $(title)"; tell; shot "proxy-$p"; gone }
proxy 3129; mark; "  an agent: $((& .\hemo.exe --session firm open https://example.com/ 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; tell; & .\hemo.exe --session firm quit | Out-Null
mark; "  Edge: $(by_edge 'https://example.com/')"; tell
Set-ItemProperty $I ProxyEnable 0; [Net]::Changed(); Start-Sleep 1
$env:https_proxy = 'http://127.0.0.1:3129'; mark; "  named by the environment, an agent: $((& .\hemo.exe --session firm open https://example.com/ 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; tell; & .\hemo.exe --session firm quit | Out-Null
mark; ours 'https://example.com/'; "  and the window: $(title)"; shot 'proxy-asks'; hands type anna key tab type 'Secret-12345' key enter wait 4000; "  after a name was typed: $(title)"; tell; shot 'proxy-typed'; gone
$env:https_proxy = 'http://anna:Secret-12345@127.0.0.1:3129'; mark; "  with a name in the environment: $((& .\hemo.exe --session firm open https://example.com/ 2>&1 | Out-String).Trim() -replace '\s+', ' ')"; tell; & .\hemo.exe --session firm quit | Out-Null
Get-ChildItem out\site-*.txt, out\gate-*.txt | Where-Object Length | ForEach-Object { "$($_.Name): $(Get-Content $_ -Raw)" }
Get-Process hemo, python, pwsh, powershell -ErrorAction SilentlyContinue | Where-Object Id -ne $PID | Stop-Process -Force -ErrorAction SilentlyContinue
exit 0
