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
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(s):
        t = {'/bad.pac': bad, '/old.pac': old, '/dns.pac': dns}.get(s.path)
        s.send_response(200 if t else 404); s.send_header('Content-Type', 'application/x-ns-proxy-autoconfig'); s.end_headers(); s.wfile.write((t or '').encode())
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8770), H).serve_forever()
'@ | Set-Content out\pacs.py -Encoding ascii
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
Stop-Process $proxy, $more -Force; exit 0
