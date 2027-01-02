#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/signs10.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Signs</title><style>#a span { font-size: 40px; white-space: pre; position: absolute; left: 0; top: 0; visibility: hidden }</style><div id=a></div><script>
const BLOCKS = [[0x2010, 0x2027], [0x2030, 0x205E], [0x2070, 0x209C], [0x20A0, 0x20C0], [0x2100, 0x218B], [0x2190, 0x21FF], [0x2200, 0x22FF], [0x2300, 0x23FF], [0x2400, 0x244A], [0x2460, 0x24FF], [0x2500, 0x257F], [0x2580, 0x25FF], [0x2600, 0x26FF], [0x2700, 0x27BF], [0x27C0, 0x27FF], [0x2800, 0x28FF], [0x2900, 0x29FF], [0x2A00, 0x2AFF], [0x2B00, 0x2BFF], [0x2E00, 0x2E5D], [0x3000, 0x303F], [0x1F100, 0x1F1AD], [0x1F650, 0x1F67F], [0x1F780, 0x1F7EB], [0x1F800, 0x1F8B1]]
const [who, which, only] = location.search.slice(1).split('-'), FONTS = [['Helvetica, sans-serif', 'monospace', 'system-ui', 'serif'][which]], all = []
for (const [from, to] of only ? [BLOCKS[only]] : BLOCKS) for (let c = from; c <= to; c++) all.push(c)
const spans = all.map(c => FONTS.map(f => { const s = document.createElement('span'); s.style.fontFamily = f; s.textContent = String.fromCodePoint(c); a.append(s); return s }))
const widths = () => spans.map(l => l.map(s => s.getBoundingClientRect().width.toFixed(1)).join(' '))
const canvas = document.createElement('canvas'), g = canvas.getContext('2d', { willReadFrequently: true }); canvas.width = canvas.height = 64
const look = text => { g.clearRect(0, 0, 64, 64); g.font = '40px ' + FONTS[0]; g.fillText(text, 8, 48); let sum = 0, dark = 0; for (const [i, v] of g.getImageData(0, 0, 64, 64).data.entries()) if (v) sum = (sum * 31 + i * v) % 1000000007, dark++; return [sum, dark] }
let last = '', calm = 0, rounds = 0
const wait = () => { const now = widths().join(); calm = now === last ? calm + 1 : 0; last = now; if (calm < 3 && rounds++ < 60) return setTimeout(wait, 300)
  const none = look('\u0378')[0], lines = widths(), said = all.map((c, i) => { const [sum, dark] = look(String.fromCodePoint(c)); return `U+${c.toString(16).toUpperCase()} ${lines[i]} ${sum === none && dark ? 'box' : dark ? 'there' : 'empty'}` }).join('\n') + '\n'
  fetch('http://127.0.0.1:8773/' + who + which, { method: 'POST', mode: 'no-cors', body: said }).then(() => document.title = 'Signs are there') }
setTimeout(wait, 400)
</script>
PAGE
cat > site/signs10p.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>Signs to look at</title><body style="margin: 8px; font: 22px/32px Helvetica, sans-serif; width: 1180px"><script>
for (const [from, to] of [[0x2190, 0x21FF], [0x2200, 0x22FF], [0x2300, 0x23FF], [0x2460, 0x24FF], [0x2500, 0x25FF], [0x2600, 0x27BF], [0x27F0, 0x27FF], [0x2900, 0x297F], [0x2B00, 0x2B5F]]) { const p = document.createElement('div'); let t = ''; for (let c = from; c <= to; c++) t += String.fromCodePoint(c) + '\uFE0E '; p.textContent = t; document.body.append(p) }
</script>
PAGE
U=http://127.0.0.1:8765; cat > /tmp/takes.py <<'TAKES'
import http.server, socketserver
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8773
class Takes(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        open('out/signs-' + ''.join(c for c in self.path if c.isalnum()) + '.txt', 'ab').write(self.rfile.read(int(self.headers['content-length']))); self.send_response(204); self.end_headers()
    def log_message(self, *a): pass
Here(('127.0.0.1', 8773), Takes).serve_forever()
TAKES
python3 /tmp/takes.py & takes=$!; has() { cat out/signs-$1.txt 2> /dev/null | wc -l | tr -d ' '; }; came() { for i in $(seq 90); do [ "$(has $1)" = 3606 ] && break; sleep 1; done; sleep 0.5; wc -l out/signs-$1.txt | sed 's/ out.signs-/ /' | tr '\n' ' '; }
for k in 0 1 2 3; do ("$C" --headless=new --user-data-dir=/tmp/c-si "$U/signs10.html?chrome-$k" > /dev/null 2>&1 < /dev/null) & came chrome$k; pkill -f 'Google Chrome'; sleep 1; done; echo; "$C" --headless=new --user-data-dir=/tmp/c-si2 --window-size=1200,2600 --screenshot="$PWD/out/signs-chrome.png" --virtual-time-budget=8000 $U/signs10p.html > /dev/null 2>&1
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf /tmp/m-$w; mkdir /tmp/m-$w; ditto -xk /tmp/$w.zip /tmp/m-$w; B="/tmp/m-$w/Hemoglobin.app/Contents/MacOS/hemo --session signs$w"; /tmp/m-$w/Hemoglobin.app/Contents/MacOS/hemo --version; for k in 0 1 2 3; do for b in $(seq 0 24); do n=$(has $w$k); $B open "$U/signs10.html?$w-$k-$b" --size 1200x2600@1 > /dev/null; for i in $(seq 80); do [ "$(has $w$k)" != "$n" ] && break; sleep 0.25; done; done; came $w$k; done; echo
  $B open $U/signs10p.html > /dev/null; sleep 3; $B screenshot "$PWD/out/signs-$w.png" | tail -1; $B quit > /dev/null 2>&1; done; kill $takes; pkill -x hemo
python3 - <<'PY'
import glob, os, unicodedata
def read(w):
    d = {}
    for k in range(4):
        for l in open(f'out/signs-{w}{k}.txt') if os.path.exists(f'out/signs-{w}{k}.txt') else []:
            p = l.split()
            if len(p) == 3: d.setdefault(int(p[0][2:], 16), ([0] * 4, [''] * 4)); d[int(p[0][2:], 16)][0][k] = float(p[1]); d[int(p[0][2:], 16)][1][k] = p[2]
    return {c: (x, y[0]) for c, (x, y) in d.items()}
chrome, new, old = read('chrome'), read('trial'), read('old'); fonts = ['Helvetica', 'monospace', 'system-ui', 'serif']
def name(c): return f"U+{c:04X} {chr(c)} {unicodedata.name(chr(c), '?').lower()[:40]}"
print(f'  signs: Chrome {len(chrome)}, trial {len(new)}, old {len(old)}')
off = lambda d, c, k: c not in d or abs(d[c][0][k] - chrome[c][0][k]) > .6
for w, d in (('trial', new), ('old', old)):
    if d: print(f'  {w}: another width than in Chrome:', ', '.join(f'{f} {sum(off(d, c, k) for c in chrome)}' for k, f in enumerate(fonts)), '| empty boxes that Chrome has as signs:', sum(d.get(c, (0, ''))[1] == 'box' and chrome[c][1] == 'there' for c in chrome), '| nothing at all where Chrome has a sign:', sum(d.get(c, (0, ''))[1] == 'empty' and chrome[c][1] == 'there' for c in chrome))
worse = [(c, k) for c in chrome for k in range(4) if off(new, c, k) and not off(old, c, k)] if new and old else []
better = [(c, k) for c in chrome for k in range(4) if not off(new, c, k) and off(old, c, k)] if new and old else []
print(f'  worse than the old one: {len(worse)}, better: {len(better)}')
for c, k in worse[:60]: print(f'    WORSE {name(c)}, {fonts[k]}: Chrome {chrome[c][0][k]}, old {old[c][0][k]}, trial {new.get(c, ([0] * 4,))[0][k]}')
boxes = [c for c in chrome if new.get(c, (0, ''))[1] in ('box', 'empty') and chrome[c][1] == 'there']
for c in boxes[:60]: print(f'    NOT THERE {name(c)}: old {old.get(c, (0, "?"))[1]}')
still = {}
for c in chrome:
    if off(new, c, 0): still.setdefault(c >> 8, []).append(c)
for b, l in sorted(still.items()): print(f'    block {b:02X}: {len(l)} with another width in Helvetica: {" ".join(chr(c) for c in l[:40])}')
PY
rm -rf /tmp/m-* /tmp/c-si /tmp/c-si2; true
