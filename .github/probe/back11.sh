#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; S=http://127.0.0.1:8768
cat > /tmp/shop11.py <<'PY'
import http.server, itertools, socketserver, sys, urllib.parse
count, known = itertools.count(1), {}
class Shop(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def say(self, status, body='', **more):
        d = f'<!doctype html><meta charset=utf-8>{body}'.encode(); self.send_response(status); self.send_header('content-type', 'text/html'); self.send_header('cache-control', 'no-store')
        for k, v in more.items(): self.send_header(k.replace('_', '-'), v)
        self.send_header('content-length', str(len(d))); self.end_headers(); self.wfile.write(d)
    def who(self): return known.get(next((x.split('=')[1] for x in self.headers.get('cookie', '').split('; ') if x.startswith('sid=')), ''))
    def do_GET(self):
        p, n = self.path.split('?')[0], next(count)
        if p == '/in': known[f's{n}'] = 'ada'; return self.say(303, location='/box', set_cookie=f'sid=s{n}; HttpOnly; Path=/; SameSite=Lax')
        if p in ('/out', '/quiet-out'):
            known.pop(next((x.split('=')[1] for x in self.headers.get('cookie', '').split('; ') if x.startswith('sid=')), ''), 0)
            return self.say(204 if p == '/quiet-out' else 303, location='/door', set_cookie='sid=; HttpOnly; Path=/; Max-Age=0')
        if p == '/door': return self.say(200, '<title>Door</title><h1>Sign in</h1>')
        if not self.who(): return self.say(303, location='/door')
        if p == '/box': return self.say(200, f'<title>Box of ada, {n}</title><h1>Letters of ada</h1><script>onkeydown = e => {{ if (e.metaKey) return; if (e.key === "a") location = "/page"; if (e.key === "b") location = "/out"; if (e.key === "c") f.submit(); if (e.key === "d") fetch("/quiet-out").then(() => location = "/door") }}</script><form id=f method=post action=/out></form>')
        self.say(200, '<title>Page</title><h1>A page</h1>')
    def do_POST(self): self.rfile.read(int(self.headers.get('content-length') or 0)); self.do_GET()
socketserver.ThreadingTCPServer.allow_reuse_address = True; socketserver.ThreadingTCPServer(('127.0.0.1', 8768), Shop).serve_forever()
PY
python3 /tmp/shop11.py & shop=$!
cat > /tmp/titles11.m <<'M'
#import <Cocoa/Cocoa.h>
int main(int c, char **v) { @autoreleasepool { double t0 = NSProcessInfo.processInfo.systemUptime, most = atof(v[1]); NSString *last = @"";
  while (NSProcessInfo.processInfo.systemUptime < t0 + most) { @autoreleasepool { for (NSDictionary *w in CFBridgingRelease(CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly | kCGWindowListExcludeDesktopElements, kCGNullWindowID))) { if (![w[(id)kCGWindowOwnerName] isEqual:@(v[2])] || [w[(id)kCGWindowLayer] intValue]) continue;
    NSString *t = [w[(id)kCGWindowName] ?: @"" componentsSeparatedByString:@" — "][0]; if (![t isEqual:last]) { printf("%s%s at %.0f", last.length ? ", " : "", t.UTF8String, (NSProcessInfo.processInfo.systemUptime - t0) * 1000); last = t; } break; } usleep(30000); } } puts(""); } return 0; }
M
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/titles11 /tmp/titles11.m 2>&1 | grep -A3 error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1800; }; back() { /tmp/titles11 2.6 Hemoglobin > /tmp/t.txt & local p=$!; sleep 0.35; hands key 33 cmd; wait $p; echo "    $1, then Back: $(cat /tmp/t.txt)"; shot "$w-${1// /-}"; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $S/door; sleep 6; events "set frontmost of $US to true" > /dev/null; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  for way in 'a link=a=0' 'signed out by a link=b=11' 'signed out by a form=c=8' 'signed out by a script=d=2'; do go $S/in; title "    signed in"; hands key ${way##*=} wait 1600; back "${way%%=*}"; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
kill $shop; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
