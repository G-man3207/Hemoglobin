#!/bin/bash
. .github/mac-tools.sh; set +u
make_app; A=$PWD/out/Hemoglobin.app
cat > site/first.html <<'H'
<!doctype html><title>First</title><p>Some text, <b>bold</b> <i>and more</i><p style="font-family: Georgia">Georgia</p><script>requestAnimationFrame(() => requestAnimationFrame(() => fetch('/painted?' + location.search.slice(1))))</script>
H
sed 's/Some text,/日本語 한국어 العربية עברית ไทย हिन्दी 😀 ✓/' site/first.html > site/many.html
cat > /tmp/clock.py <<'W'
import http.server, socketserver, time, functools
class Clock(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        with open('/tmp/clock.txt', 'a') as f: f.write(f'{time.time()} {self.path}\n')
        if self.path.startswith('/painted'): self.send_response(204); self.end_headers(); return
        super().do_GET()
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8767
Here(('127.0.0.1', 8767), functools.partial(Clock, directory='site')).serve_forever()
W
python3 /tmp/clock.py & clock=$!; sleep 1
once() { # NAME APP PAGE
  : > /tmp/clock.txt; local n=$RANDOM t0=$(python3 -c 'import time; print(time.time())'); open -a "$2" "http://127.0.0.1:8767/$3?$n"; for i in $(seq 200); do grep -q "painted?$n" /tmp/clock.txt && break; sleep 0.05; done
  python3 - "$1" $t0 $n <<'W'
import sys
name, t0, n = sys.argv[1], float(sys.argv[2]), sys.argv[3]; all = [l.split() for l in open('/tmp/clock.txt')]
f = lambda w: next((round((float(t) - t0) * 1000) for t, p in all if w in p and n in p), None)
print(f'  {name}: the page is asked for after {f("?" + n)} ms, its first picture is there after {f("painted")} ms')
W
}
gone() { osascript -e "quit app \"$1\"" > /dev/null 2>&1; sleep 2.5; }
fresh() { rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; sudo purge; sleep 2; }
echo "  fonts: $(find /System/Library/Fonts /Library/Fonts ~/Library/Fonts -type f 2>/dev/null | wc -l) files, $(du -shc /System/Library/Fonts /Library/Fonts 2>/dev/null | tail -1 | cut -f1)"
for i in 1 2 3; do fresh; once "ours, never seen" $A first.html; hands key 12 cmd wait 2500; done
for i in 1 2 3; do once "ours, again" $A first.html; hands key 12 cmd wait 2500; done
for i in 1 2; do fresh; once "ours, never seen, many scripts" $A many.html; hands key 12 cmd wait 2500; once "ours, again, many scripts" $A many.html; hands key 12 cmd wait 2500; done
for i in 1 2; do rm -rf ~/Library/Application\ Support/Google/Chrome ~/Library/Caches/Google; sudo purge; sleep 2; once "Chrome, never seen" 'Google Chrome' first.html; sleep 1; gone 'Google Chrome'; once "Chrome, again" 'Google Chrome' first.html; gone 'Google Chrome'; done
kill $clock; rm -rf out/Hemoglobin.app; true
