#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; D=~/Downloads; mkdir -p $D
cat > /tmp/fast.py <<'PY'
import http.server, socketserver
piece = bytes(range(256)) * 4096
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8771
class Fast(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        n = 1024 if 'large' in self.path else 1
        self.send_response(200); self.send_header('content-type', 'application/octet-stream'); self.send_header('content-length', str(n * len(piece) if n > 1 else 1000)); self.end_headers()
        try:
            for _ in range(n): self.wfile.write(piece if n > 1 else piece[:1000])
        except OSError: pass
    def log_message(self, *a): pass
Here(('127.0.0.1', 8771), Fast).serve_forever()
PY
python3 /tmp/fast.py & fast=$!
echo '<!doctype html><title>Files</title><a href=http://127.0.0.1:8771/small.bin style="position: absolute; left: 40px; top: 60px; width: 200px; height: 40px; background: #cde">small</a><a href=http://127.0.0.1:8771/large.bin style="position: absolute; left: 40px; top: 140px; width: 200px; height: 40px; background: #cde">large</a>' > site/files.html
until_there() { perl -MTime::HiRes=time,sleep -e '($f, $n, $x, $y) = @ARGV; if (!fork) { exec qw(osascript -l JavaScript .github/mac-hands.js click), $x, $y } $t = time; until ((-s $f || 0) >= $n || time - $t > 60) { sleep 0.002 } printf "%d", (time - $t) * 1000' "$D/$1" $2 $3; }
for i in $(seq ${TIMES:-3}); do for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m $D/*.bin; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U/files.html; sleep 6; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {900, 620}" > /dev/null; sleep 0.6
  small=; for k in 1 2 3 4 5 6 7 8 9 10; do small="$small $(until_there small.bin 1000 "$(at 100 160)")"; sleep 0.7; rm -f $D/*.bin; sleep 0.2; done
  large=; for k in 1 2 3; do large="$large $(until_there large.bin 1073741824 "$(at 100 240)")"; sleep 1; size=$(stat -f %z $D/large.bin); rm -f $D/*.bin; sleep 0.5; done; [ $i = 1 ] && shot "$which-files"
  echo "  $which $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version), round $i | a small file, ms:$small | $size bytes, ms:$large"; hands key 12 cmd wait 1500; pkill -x hemo; sleep 0.5; done; done
echo "  what the disk takes here by itself, ms for each write of 32 MB: $(python3 - <<'PY'
import fcntl, os, time
f = os.open('/tmp/s.bin', os.O_RDWR | os.O_CREAT); d = bytes(32 << 20); out = []
for how in ('nothing', 'fsync', 'F_FULLFSYNC'):
    t = []
    for _ in range(8):
        a = time.time(); os.write(f, d)
        if how == 'fsync': os.fsync(f)
        if how == 'F_FULLFSYNC': fcntl.fcntl(f, 51)
        t.append((time.time() - a) * 1000)
    out.append(f'{how} {sorted(t)[4]:.0f} (at most {max(t):.0f})')
print(', '.join(out)); os.unlink('/tmp/s.bin')
PY
)"; kill $fast; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H" $D/*.bin; true
