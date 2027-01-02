#!/bin/bash
. .github/mac-tools.sh; set +u
make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.35; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
good=0; all=0
says() { local is; is=$(now); all=$((all + 1)); if grep -qE -- "$2" <<< "$is"; then good=$((good + 1)); echo "  ok    $1"; else echo "  WRONG $1: “${is}”, without $2"; shot "wrong-$all"; fi; }
cat > /tmp/proxy.py <<'PY'
import http.server, socketserver, sys, time
port = int(sys.argv[1])
SCRIPT = b'''function FindProxyForURL(url, host) {
  if (host == 'direct.example') return 'DIRECT';
  if (host == 'loops.example') { for (;;); }
  if (host == 'odd.example') { throw new Error('no'); }
  if (host == 'second.example') return 'PROXY 127.0.0.1:8898; DIRECT';
  if (isPlainHostName(host)) return 'DIRECT';
  return 'PROXY 127.0.0.1:8899; PROXY 127.0.0.1:1; DIRECT';
}'''
class P(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        print(self.path, self.headers.get('user-agent', '')[:60], self.headers.get('proxy-authorization', ''), flush=True)
        if port == 8896 and self.headers.get('proxy-authorization') != 'Basic bWU6cHc=':
            self.send_response(407); self.send_header('proxy-authenticate', 'Basic realm="Office"'); self.send_header('content-length', '0'); self.end_headers(); return
        body = SCRIPT if self.path == '/a.pac' else f'<!doctype html><title>By {port}: {self.path}</title><h1>By {port}</h1>'.encode()
        self.send_response(200); self.send_header('content-type', 'application/x-ns-proxy-autoconfig' if self.path == '/a.pac' else 'text/html'); self.send_header('content-length', str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_CONNECT(self): print('CONNECT', self.path, flush=True); self.send_error(502)
    def log_message(self, *a): pass
socketserver.ThreadingTCPServer.allow_reuse_address = True; socketserver.ThreadingTCPServer.daemon_threads = True
socketserver.ThreadingTCPServer(('127.0.0.1', port), P).serve_forever()
PY
for p in 8899 8898 8896; do python3 /tmp/proxy.py $p > /tmp/proxy-$p.txt 2>&1 & done; sleep 1
net=$(networksetup -listallnetworkservices | sed -n 2p); echo "  the network is called $net"
helpers() { ps -axo pid=,rss=,command= | grep -- '--ways' | grep -v grep | awk '{ printf "%s of %d MB; ", $1, $2 / 1024 }'; echo; }
real=https://example.com/
echo '--- Without anything'
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1
go $real 2500; says 'a website, directly' 'Example Domain'; go http://a.example/ 2500; echo "  a name that isn't there: $(now)"; echo "  helpers: $(helpers)"
timed() { for u in https://example.org/ https://example.net/ https://www.iana.org/; do go http://127.0.0.1:8765/ 300; t=$(python3 -c 'import time; print(time.time())'); go $u 0; for i in $(seq 60); do x=$(now); case $x in *Example*|*Internet*) break;; esac; done; echo "  $u: ${x} after $(python3 -c "import time; print(round(time.time() - $t, 1))") s"; done; }
timed
echo '--- A script, set while the window is in front'
sudo networksetup -setautoproxyurl "$net" http://127.0.0.1:8899/a.pac; sleep 2; scutil --proxy | tr '\n' ' '; echo; echo "  helpers: $(helpers)"
go http://a.example/x 2500; says 'the script sends it to the proxy' 'By 8899: http://a.example/x'; go http://second.example/y 1500; says 'and this one to another' 'By 8898: http://second.example/y'
go http://127.0.0.1:8765/ 1500; echo "  this computer, directly: $(now)"; go http://direct.example/ 2500; echo "  DIRECT, and no such name: $(now)"; shot 'direct'
go https://a.example/ 2500; echo "  TLS through a proxy that doesn't let it: $(now)"; shot 'connect'; grep CONNECT /tmp/proxy-8899.txt | head -3
echo "  helpers: $(helpers)"; grep -c 'a.pac' /tmp/proxy-8899.txt | sed 's/^/  so often was the script asked for: /'; grep a.pac /tmp/proxy-8899.txt | sort | uniq -c
echo '--- Scripts that fail'
go http://odd.example/ 2500; echo "  one that throws: $(now)"
t=$(python3 -c 'import time; print(time.time())'); go http://loops.example/ 500; for i in $(seq 40); do x=$(now); case $x in *loops*|*8899*) break;; esac; sleep 0.5; done; echo "  one without an end: ${x} after $(python3 -c "import time; print(round(time.time() - $t, 1))") s"; shot 'loops'
go http://b.example/after 4000; echo "  after that nobody asks it for half a minute: $(now)"; sleep 31; go http://c.example/later 14000; echo "  and once macOS is asked again, whose own process may still be busy with that script: $(now)"
echo '--- Settings that change while the window is in front'
sudo networksetup -setautoproxystate "$net" off; sleep 2; echo "  helpers: $(helpers)"; go $real 2500; says 'without the script again directly' 'Example Domain'
sudo networksetup -setwebproxy "$net" 127.0.0.1 8898; sleep 2; go http://d.example/z 2500; says 'a proxy by name counts at once' 'By 8898: http://d.example/z'; sudo networksetup -setwebproxystate "$net" off; sleep 2; go http://d.example/zz 2500; echo "  and not any more: $(now)"
echo '--- A proxy that wants a name and a password'
sudo networksetup -setwebproxy "$net" 127.0.0.1 8896; sleep 2; go http://office.example/a 2500; shot 'proxy-asks'; hands type 'me' key 48 type 'pw' wait 300; shot 'proxy-typed'; hands key 36 wait 2500; says 'asks for them, and then lets one through' 'By 8896: http://office.example/a'; go http://office.example/b 2000; says 'and not a second time' 'By 8896: http://office.example/b'; shot 'proxy-in'
sudo networksetup -setwebproxystate "$net" off; sleep 2
echo '--- The script itself, as a VPN has it in the settings'
sudo scutil <<'S'
d.init
d.add ProxyAutoConfigEnable # 1
d.add ProxyAutoConfigJavaScript "function FindProxyForURL(url, host) { return host == 'direct.example' ? 'DIRECT' : 'PROXY 127.0.0.1:8898' }"
set State:/Network/Global/Proxies
S
sleep 2; scutil --proxy | tr '\n' ' '; echo; echo "  helpers: $(helpers)"; go http://vpn.example/v 2500; says 'counts, too, and at once' 'By 8898: http://vpn.example/v'
printf 'd.init\nset State:/Network/Global/Proxies\n' | sudo scutil; sleep 2; go $real 2500; says 'and not any more' 'Example Domain'
echo '--- A script whose server is gone'
sudo networksetup -setautoproxyurl "$net" http://127.0.0.1:8897/a.pac; sleep 2; go $real 5000; says 'goes directly' 'Example Domain'; go http://e.example/ 5000; echo "  $(now)"; shot 'no-script'
echo '--- The network is called into question: WPAD, which nobody answers here'
sudo networksetup -setautoproxystate "$net" off; sudo networksetup -setproxyautodiscovery "$net" on; sleep 3; scutil --proxy | tr '\n' ' '; echo; echo "  helpers: $(helpers)"
timed; echo '  and once more'; timed
sudo networksetup -setproxyautodiscovery "$net" off
echo '--- After a new start'
sudo networksetup -setautoproxyurl "$net" http://127.0.0.1:8899/a.pac; hands key 12 cmd wait 2500; echo "  so many are left: $(pgrep hemo | wc -l)"; open $A; sleep 5; go http://f.example/first 3000; says 'the script counts from the first page on' 'By 8899: http://f.example/first'; echo "  helpers: $(helpers)"
for u in https://www.apple.com/ https://www.wikipedia.org/; do go $u 3500; echo "  $u, which that proxy refuses: $(now)"; done
hands key 12 cmd wait 2500; echo "  so many are left: $(pgrep hemo | wc -l)"
sudo networksetup -setautoproxystate "$net" off
echo "IN ALL $good of $all are right"; cp /tmp/proxy-88*.txt out/; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
