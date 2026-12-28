# A script that chooses the proxy (PAC), run by Windows for a program that isn't a browser: how long that takes, and what comes when the script or its server is broken.
mkdir out -Force | Out-Null
$src = (Get-Content .github\probe\way.cs -Raw).Replace('if (session == IntPtr.Zero) session =', 'if (session == IntPtr.Zero || Fresh) { if (session != IntPtr.Zero) WinHttpCloseHandle(session); session =').Replace('null, null, 0);', 'null, null, 0); if (Wait > 0) { bool set = WinHttpSetTimeouts(session, Wait, Wait, Wait, Wait); } }').Replace('static IntPtr session;', 'static IntPtr session; public static bool Fresh; public static int Wait; [DllImport("winhttp")] static extern bool WinHttpCloseHandle(IntPtr h); [DllImport("winhttp")] static extern bool WinHttpSetTimeouts(IntPtr h, int a, int b, int c, int d);')
Add-Type -TypeDefinition $src
$log = "$PWD\out\proxy.txt"; '' | Set-Content $log -Encoding ascii
$proxy = Start-Process python "`"$PWD\.github\probe\proxy.py`" `"$log`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
@'
import http.server
bad = 'function FindProxyForURL(url, host) { return host.startsWithX("a") }'
old = 'function FindProxyForURL(url, host) { if (isPlainHostName(host) || dnsDomainIs(host, ".corp.test")) return "DIRECT"; if (shExpMatch(host, "*.socks.test")) return "SOCKS 127.0.0.1:1080"; if (shExpMatch(host, "*.tls.test")) return "HTTPS 127.0.0.1:3130; PROXY 127.0.0.1:3128"; if (host == "none.test") return ""; if (host == "all.test") return "DIRECT; PROXY 127.0.0.1:3128"; return url.substring(0, 6) == "https:" ? "PROXY 127.0.0.1:3129; PROXY 127.0.0.1:3128; DIRECT" : "PROXY 127.0.0.1:3128" }'
dns = 'function FindProxyForURL(url, host) { return isInNet(dnsResolve(host), "10.0.0.0", "255.0.0.0") ? "DIRECT" : "PROXY 127.0.0.1:3128" }'
two = 'function FindProxyForURL(url, host) { return "PROXY 127.0.0.1:3128" }'
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        t = {'/bad.pac': bad, '/old.pac': old, '/dns.pac': dns, '/two.pac': two, '/wpad.dat': two}.get(s.path); open(r'out\asked.txt', 'a').write('%s %s from %s\n' % (s.server.server_port, s.path, s.headers.get('User-Agent')))
        s.send_response(200 if t else 404); s.send_header('Content-Type', 'application/x-ns-proxy-autoconfig'); s.end_headers(); s.wfile.write((t or '').encode())
    def log_message(s, *a): pass
import threading
threading.Thread(target=lambda: http.server.ThreadingHTTPServer(('127.0.0.1', 80), H).serve_forever(), daemon=True).start()
http.server.ThreadingHTTPServer(('127.0.0.1', 8770), H).serve_forever()
'@ | Set-Content out\pacs.py -Encoding ascii
# Port 80 belongs to a web server there.
Stop-Service W3SVC, WAS -Force -ErrorAction SilentlyContinue; cmd /c 'net stop http /y' 2>&1 | Out-Null; Start-Sleep 2
$more = Start-Process python "`"$PWD\out\pacs.py`"" -PassThru -WindowStyle Hidden; Start-Sleep 2
$old = 'http://127.0.0.1:8770/old.pac'
"--- one session for all"; foreach ($u in 'http://a.test/', 'https://a.test/', 'http://b.test/', 'http://x.corp.test/', 'http://intranet/', 'http://x.socks.test/', 'https://x.tls.test/', 'http://none.test/', 'http://all.test/', 'http://a.test/') { [Way]::For($u, $old) }
[Way]::Fresh = $true
"--- a new session each time"; foreach ($u in 'http://c.test/', 'https://c.test/', 'http://d.test/', 'http://e.test/', 'http://f.test/') { [Way]::For($u, $old) }
"--- a script with a mistake: $([Way]::For('http://a.test/', 'http://127.0.0.1:8770/bad.pac')); again $([Way]::For('http://b.test/', 'http://127.0.0.1:8770/bad.pac'))"
"--- none there: $([Way]::For('http://a.test/', 'http://127.0.0.1:8770/nothing.pac')); again $([Way]::For('http://b.test/', 'http://127.0.0.1:8770/nothing.pac'))"
"--- nobody listens: $([Way]::For('http://a.test/', 'http://127.0.0.1:9/a.pac')); again $([Way]::For('http://b.test/', 'http://127.0.0.1:9/a.pac'))"
"--- nobody answers: $([Way]::For('http://a.test/', 'http://203.0.113.7/a.pac')); again $([Way]::For('http://b.test/', 'http://203.0.113.7/a.pac'))"
[Way]::Wait = 3000
"--- the same with 3 s to wait at the most: $([Way]::For('http://a.test/', 'http://203.0.113.8/a.pac')); again $([Way]::For('http://b.test/', 'http://203.0.113.8/a.pac'))"
"--- a script that looks up names: $([Way]::For('http://nobody.test/', 'http://127.0.0.1:8770/dns.pac')); $([Way]::For('http://example.com/', 'http://127.0.0.1:8770/dns.pac'))"
[Way]::Wait = 0
"--- a file: $(Set-Content C:\Users\Public\a.pac 'function FindProxyForURL(url, host) { return "PROXY file.test:1" }' -Encoding ascii; [Way]::For('http://a.test/', 'file:///C:/Users/Public/a.pac'))"
"--- looked for in the network: $([Way]::For('http://a.test/', $null)); again $([Way]::For('http://b.test/', $null))"
$ours = "$PWD\hemo.exe"; $zip = Get-ChildItem next -Recurse -Filter hemoglobin-windows-x86_64.zip -ErrorAction SilentlyContinue | Select-Object -First 1
if ($zip) {
  & "$env:SystemRoot\System32\tar.exe" -xf $zip.FullName hemo.exe; "ours: $(& $ours --version)"
  $K = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
  function none { foreach ($n in 'ProxyServer', 'ProxyOverride', 'AutoConfigURL') { Remove-ItemProperty $K $n -ErrorAction SilentlyContinue }; Set-ItemProperty $K ProxyEnable 0; $null = [Way]::Set(1, '', '', '') }
  function log_from { $script:from = @(Get-Content $log).Count }
  function log_since { (@(Get-Content $log) | Select-Object -Skip $from | Where-Object { $_ -notmatch 'gvt1|google|microsoft|windowsupdate' } | Sort-Object -Unique) -join '; ' }
  function ask($what, $url) { log_from; $t = Get-Date; $said = (& $ours --session firm open $url 2>&1 | Out-String).Trim() -replace '\s+', ' '; "  $what`: $($said.Substring(0, [Math]::Min(330, $said.Length))) [$([int]((Get-Date) - $t).TotalMilliseconds) ms; by way of: $(log_since)]" }
  "--- a company whose script chooses the proxy: nobody gets out but by that"
  none; ask 'before the firewall' 'https://example.com/'; & $ours --session firm quit | Out-Null
  $null = New-NetFirewallRule -DisplayName 'Nobody gets out' -Direction Outbound -Program $ours -Action Block -Profile Any; Start-Sleep 2
  ask 'nothing is set' 'https://example.com/'; & $ours --session firm quit | Out-Null
  $null = [Way]::Set(5, '', '', $old); "set: $([Way]::Says())"
  ask 'the first page' 'https://example.com/'; ask 'http has another one' 'http://neverssl.com/'; ask 'https again' 'https://www.iana.org/'; ask 'not for the script to say' 'http://127.0.0.1:8770/old.pac'
  ask 'the script says directly' 'http://x.corp.test/'; ask 'first one over TLS, then one we can speak to' 'http://x.tls.test/'
  $null = [Way]::Set(5, '', '', 'http://127.0.0.1:8770/two.pac'); Start-Sleep 4; ask 'another script, and the browser goes on running' 'https://www.gnu.org/'
  $null = [Way]::Set(5, '', '', 'http://127.0.0.1:8770/bad.pac'); Start-Sleep 4; ask 'a script with a mistake' 'https://www.debian.org/'
  $null = [Way]::Set(5, '', '', 'http://127.0.0.1:9/a.pac'); Start-Sleep 4; ask 'nobody listens where it should be' 'https://www.kernel.org/'
  $null = [Way]::Set(7, '127.0.0.1:3129', '', $old); Start-Sleep 4; ask 'a script and a proxy by name' 'http://neverssl.com/'
  & $ours --session firm quit | Out-Null
  "--- a window with four tabs that begin at once"
  Add-Type -AssemblyName System.Drawing, System.Windows.Forms; Add-Type -Path .github\probe\win-hands.cs -ReferencedAssemblies System.Drawing, System.Windows.Forms; [Hands]::Sharp()
  $null = [Way]::Set(5, '', '', $old); log_from; $w = Start-Process $ours 'https://example.com/ https://example.org/ https://example.net/ https://www.iana.org/' -PassThru -NoNewWindow; Start-Sleep 9; "  title: $([Hands]::Title()), by way of: $(log_since)"; [Hands]::Shot("$PWD\out\by-script.png"); Get-Process hemo | Stop-Process -Force; Start-Sleep 1
  "--- the network names the script"
  # Windows asks for wpad in the domain of the computer, and remembers that there was none until its service begins anew.
  $domains = @((Get-DnsClientGlobalSetting).SuffixSearchList) + @(Get-DnsClient | ForEach-Object ConnectionSpecificSuffix) + @((Get-ItemProperty HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters).Domain) | Where-Object { $_ } | Sort-Object -Unique; "domains: $($domains -join ', ')"
  Add-Content "$env:SystemRoot\System32\drivers\etc\hosts" ("`r`n127.0.0.1 wpad" + (($domains | ForEach-Object { "`r`n127.0.0.1 wpad.$_" }) -join '')); ipconfig /flushdns | Out-Null
  $null = [Way]::Set(9, '', '', ''); "set: $([Way]::Says())"; $id = (Get-CimInstance Win32_Service -Filter "Name='WinHttpAutoProxySvc'").ProcessId; "its service: $id"; if ($id) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }; Start-Sleep 3
  "by a.example: $([Way]::For('http://a.example/', $null)); again $([Way]::For('http://a.example/', $null))"; "asked: $((Get-Content out\asked.txt | Where-Object { $_ -match 'wpad' } | Select-Object -Last 3) -join '; ')"
  ask 'the first page' 'https://example.com/'; ask 'another one' 'https://www.iana.org/'; & $ours --session firm quit | Out-Null
  "--- the same, and Windows doesn't know it yet"; $id = (Get-CimInstance Win32_Service -Filter "Name='WinHttpAutoProxySvc'").ProcessId; if ($id) { Stop-Process -Id $id -Force -ErrorAction SilentlyContinue }; Start-Sleep 3
  ask 'the first page' 'https://example.com/'; Start-Sleep 4; ask 'after 4 s' 'https://www.iana.org/'; & $ours --session firm quit | Out-Null
  Remove-NetFirewallRule -DisplayName 'Nobody gets out'; none
}
Stop-Process $proxy, $more -Force; exit 0
