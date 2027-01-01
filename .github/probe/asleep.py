# asleep.py LOG: http://127.0.0.1:8765/mix has what keeps a line open for hours: a WebSocket, an EventSource and a question that is answered after 20 s, and asks again. Each says so here when it begins, and begins again as soon as it hears that its line is gone. /p/NAME: an ordinary page.
import base64, hashlib, http.server, struct, sys, threading, time
LOG = open(sys.argv[1], 'a', encoding='ascii', buffering=1); T = time.time()
def say(s, what): LOG.write('%.1f %s from %d\n' % (time.time(), what, s.client_address[1]))
MIX = b"""<!doctype html><html lang=en><meta charset=utf-8><title>mix</title><h1>mix</h1><p id=a>?<p id=b>?<p id=c>?<p><button id=go autofocus>Play</button> <audio id=song src=/song.wav controls></audio><script>
go.onclick = () => song.play()
for (const k of ['play', 'pause', 'ended']) song.addEventListener(k, () => fetch('/say?' + k + '=' + song.currentTime.toFixed(1)))
let n = { ws: 0, sse: 0, poll: 0 }
const show = (k, v) => document.getElementById(k).textContent = v
function ws() { const s = new WebSocket('ws://' + location.host + '/ws?' + n.ws++); s.onmessage = e => show('a', 'ws ' + e.data); const t = setInterval(() => s.readyState === 1 && s.send('hi'), 2000); s.onclose = () => { clearInterval(t); show('a', 'ws closed'); setTimeout(ws, 300) } }
function sse() { const s = new EventSource('/sse?' + n.sse++); s.onmessage = e => show('b', 'sse ' + e.data); s.onerror = () => { show('b', 'sse error ' + s.readyState); s.close(); setTimeout(sse, 300) } }
async function poll() { try { show('c', 'poll ' + await (await fetch('/poll?' + n.poll++)).text()) } catch (e) { show('c', 'poll ' + e) } setTimeout(poll, 300) }
ws(); sse(); poll()
</script>"""
# Ten minutes of a quiet tone.
N = 600 * 8000; SONG = b'RIFF' + struct.pack('<I', 36 + N) + b'WAVEfmt ' + struct.pack('<IHHIIHH', 16, 1, 1, 8000, 8000, 1, 8) + b'data' + struct.pack('<I', N) + bytes(128 + (8 if i % 40 < 20 else -8) for i in range(40)) * (N // 40)
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def page(s, b, kind='text/html; charset=utf-8'): s.send_response(200); s.send_header('Content-Type', kind); s.send_header('Content-Length', str(len(b))); s.end_headers(); s.wfile.write(b)
    def do_GET(s):
        p = s.path.split('?')[0]; say(s, 'asked ' + s.path)
        try:
            if p == '/ws':
                k = base64.b64encode(hashlib.sha1((s.headers['Sec-WebSocket-Key'] + '258EAFA5-E914-47DA-95CA-C5AB0DC85B11').encode()).digest()).decode()
                s.wfile.write(('HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: %s\r\n\r\n' % k).encode()); s.close_connection = True
                def hear():
                    try:
                        while True:
                            a = s.rfile.read(2); n = a[1] & 127; m = s.rfile.read(4); d = bytes(x ^ m[i % 4] for i, x in enumerate(s.rfile.read(n)))
                            if a[0] & 15 == 8: return
                            say(s, 'heard ' + d.decode('ascii', 'replace')); s.wfile.write(struct.pack('BB', 0x81, n) + d)
                    except (OSError, IndexError): pass
                threading.Thread(target=hear, daemon=True).start()
                for i in range(100000): b = str(i).encode(); s.wfile.write(struct.pack('BB', 0x81, len(b)) + b); time.sleep(1)
            elif p == '/sse':
                s.send_response(200); s.send_header('Content-Type', 'text/event-stream'); s.end_headers(); s.close_connection = True
                for i in range(100000): s.wfile.write(b'data: %d\n\n' % i); s.wfile.flush(); time.sleep(1)
            elif p == '/poll': time.sleep(20); s.page(b'yes', 'text/plain')
            elif p == '/mix': s.page(MIX)
            elif p == '/song.wav': s.page(SONG, 'audio/wav')
            elif p == '/say': s.page(b'', 'text/plain')
            elif p.startswith('/p/'): s.page(b'<!doctype html><html lang=en><title>%s</title><h1>%s</h1>' % ((p[3:].encode(),) * 2))
            else: s.send_response(404); s.send_header('Content-Length', '0'); s.end_headers()
        except OSError as e: say(s, 'lost ' + s.path)
    def log_message(s, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', 8765), H).serve_forever()
