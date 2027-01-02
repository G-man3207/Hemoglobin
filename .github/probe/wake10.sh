#!/bin/bash
. .github/mac-tools.sh; set +u; A=/tmp/m/Hemoglobin.app; H="$HOME/Library/Application Support/hemo"
cat > site/wake.html <<'PAGE'
<!doctype html><title>Wake</title><script>
const at = 'http://127.0.0.1:8776', n = { e: 0, w: 0, q: 0 }, say = () => { document.title = `Wake e${n.e} w${n.w} q${n.q}` }
new EventSource(at + '/events').onopen = () => { n.e++; say() }
const ws = () => { const s = new WebSocket('ws://127.0.0.1:8776/ws'); s.onopen = () => { n.w++; say() }; s.onclose = () => setTimeout(ws, 50) }; ws()
const ask = () => { n.q++; say(); fetch(at + '/wait').then(r => r.text()).then(ask, () => setTimeout(ask, 50)) }; ask()
</script><h1>Wake
PAGE
cat > /tmp/wake.py <<'PY'
import base64, hashlib, http.server, socketserver, time
mute, woke, began = 0.0, 0.0, time.monotonic()
class S(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def do_GET(self):
        global mute, woke
        born = time.monotonic(); me = self.connection
        if self.path == '/mute': mute = woke = born; self.send_response(200); self.send_header('content-length', '0'); self.end_headers(); return
        print(f'      {self.path[1:]} is back after {born - woke:.1f} s' if woke else f'      {self.path[1:]} is there {born - began:.1f} s after the server', flush=True)
        self.close_connection = True
        if self.path == '/ws':
            key = base64.b64encode(hashlib.sha1((self.headers['sec-websocket-key'] + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').encode()).digest()).decode()
            me.sendall(f'HTTP/1.1 101 Switching Protocols\r\nupgrade: websocket\r\nconnection: Upgrade\r\nsec-websocket-accept: {key}\r\n\r\n'.encode())
        elif self.path == '/events': me.sendall(b'HTTP/1.1 200 OK\r\ncontent-type: text/event-stream\r\naccess-control-allow-origin: *\r\n\r\n')
        try:
            while True:
                time.sleep(1)
                if born < mute: continue
                if self.path == '/ws': me.sendall(b'\x81\x01x')
                elif self.path == '/events': me.sendall(b'data: x\n\n')
        except OSError: pass
class T(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8776
T(('127.0.0.1', 8776), S).serve_forever()
PY
sudo systemsetup -setusingnetworktime off > /dev/null 2>&1; sudo launchctl bootout system/com.apple.timed 2> /dev/null
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"
  for way in ${WAYS:-wake quiet walk}; do python3 /tmp/wake.py & s=$!; sleep 1; echo "    $way"; open -a $A "http://127.0.0.1:8765/wake.html"; for i in $(seq ${SOON:-9}); do sleep 1; echo "      $i s: $(events "get name of window 1 of $US" | cut -c1-50)"; done; curl -s http://127.0.0.1:8776/mute
    [ $way = walk ] || sudo date "$(date -v+10M +%m%d%H%M%Y.%S)" > /dev/null; [ $way = quiet ] || { sudo route -n add -host 203.0.113.9 127.0.0.1 > /dev/null; sudo route -n delete -host 203.0.113.9 > /dev/null; }
    sleep ${FOR:-60}; echo "      after ${FOR:-60} s: $(events "get name of window 1 of $US" | cut -c1-60)"; events "set frontmost of $US to true" > /dev/null; hands key 12 cmd wait 2000; pkill -x hemo; kill $s; wait $s 2> /dev/null; done; done
rm -rf /tmp/m "$H"; true
