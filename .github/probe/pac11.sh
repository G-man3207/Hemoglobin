#!/bin/bash
set +u; P=.github/probe; sw_vers -productVersion; clang -fobjc-arc -framework Foundation -framework CFNetwork -Wno-deprecated-declarations -o /tmp/pac11 $P/pac11.m 2>&1 | grep -A3 error; /tmp/pac11
cat > /tmp/first.py <<'PY'
import socketserver, sys
class First(socketserver.BaseRequestHandler):
    def handle(self):
        self.request.settimeout(3)
        try: d = self.request.recv(2000)
        except OSError as e: d = repr(e).encode()
        print('      the proxy hears first:', f'TLS ({d[:3].hex(" ")}, {len(d)} bytes), for the name ' + ('localhost' if b'localhost' in d else 'site.example' if b'site.example' in d else 'none') if d[:1] == b'\x16' else d.split(b'\r\n')[0].decode(errors='replace')[:90], flush=True)
socketserver.ThreadingTCPServer.allow_reuse_address = True; socketserver.ThreadingTCPServer(('127.0.0.1', int(sys.argv[1])), First).serve_forever()
PY
python3 -u /tmp/first.py 18467 & l=$!; sleep 1; /tmp/pac11 18467
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; for says in PROXY HTTPS; do for to in http https; do echo "  Chrome, $says, $to://site.example/"; perl -e 'alarm 12; exec @ARGV' "$C" --headless=new --user-data-dir=/tmp/c-pac-$says-$to --no-first-run --proxy-pac-url="data:application/x-ns-proxy-autoconfig,function%20FindProxyForURL(u,h)%7Breturn%20h=='site.example'?'$says%20localhost:18467':'DIRECT'%7D" --dump-dom $to://site.example/ > /dev/null 2>&1; done; done
kill $l; rm -rf /tmp/c-pac-*; true
