#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; B=$A/Contents/MacOS/hemo; C='/Applications/Google Chrome.app'; which=${WHO:-trial}
cat > /tmp/see.py <<'PY'
import http.server, socketserver, time
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8772
class See(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        open('/tmp/see.log', 'a').write(f'{self.path} {time.time() * 1000:.0f}\n'); d = b'<!doctype html><title>Seen</title><h1>A page</h1><script>requestAnimationFrame(() => requestAnimationFrame(() => fetch("/painted")))</script>'
        self.send_response(200); self.send_header('content-type', 'text/html'); self.send_header('content-length', str(len(d))); self.send_header('cache-control', 'no-store'); self.end_headers(); self.wfile.write(d)
    def log_message(self, *a): pass
Here(('127.0.0.1', 8772), See).serve_forever()
PY
python3 /tmp/see.py & see=$!
cat > /tmp/advise.c <<'S'
#include <fcntl.h>
#include <stdio.h>
#include <sys/stat.h>
int main(int c, char **v) { int f = open(v[1], O_RDONLY); struct stat s; fstat(f, &s); for (off_t at = 0; at < s.st_size; at += 1 << 20) { struct radvisory r = { at, 1 << 20 }; if (fcntl(f, F_RDADVISE, &r)) perror("rdadvise"); } return 0; }
S
cat > /tmp/evict.c <<'S'
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <sys/stat.h>
#include <unistd.h>
int main(int c, char **v) { int f = open(v[1], O_RDONLY); struct stat s; fstat(f, &s); size_t n = s.st_size, page = getpagesize(), all = (n + page - 1) / page, in = 0; char *p = mmap(0, n, PROT_READ, MAP_SHARED, f, 0), *m = malloc(all);
  if (c < 3 && msync(p, n, MS_INVALIDATE)) perror("msync"); mincore(p, n, m); for (size_t i = 0; i < all; i++) in += m[i] & 1; printf("%.1f of %.1f MB", in * page / 1e6, n / 1e6); return 0; }
S
cc -O2 -o /tmp/evict /tmp/evict.c 2>&1 | grep error; cc -O2 -o /tmp/advise /tmp/advise.c 2>&1 | grep error; ms() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }
once() { pkill -9 -x hemo; pkill -9 -f 'Google Chrome'; sleep 1; [ "$2" = warm ] || { [ -n "$PURGE" ] && { sudo purge; sleep 1.5; }; /tmp/evict $B > /tmp/evicted; }; case $2 in ahead) cat $B > /dev/null; sleep 0.5;; asked) /tmp/advise $B;; esac; : > /tmp/see.log; local t=$(ms)
  if [ "$1" = chrome ]; then open -na "$C" --args --user-data-dir=/tmp/c-cold --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8772/start; else open -a $A http://127.0.0.1:8772/start; fi
  for i in $(seq 300); do grep -q painted /tmp/see.log && break; sleep 0.05; done; awk -v t=$t '/start/ && !a {a = $2 - t} /painted/ {b = $2 - t} END {print a + 0, b + 0}' /tmp/see.log; }
echo "of our program in memory after a start: $(rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; once hemo warm > /dev/null; /tmp/evict $B look), thrown out while nothing runs: $(pkill -9 -x hemo; sleep 1; /tmp/evict $B), after the next one: $(once hemo cold > /dev/null; /tmp/evict $B look)"
rm -rf "$H" /tmp/m /tmp/c-cold; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; $B --version; once hemo warm > /dev/null; once chrome warm > /dev/null; once hemo warm > /dev/null
for i in $(seq ${TIMES:-7}); do for how in cold ahead asked warm; do echo "  hemo $how: $(once hemo $how)"; done; [ $i -le 3 ] && echo "  chrome warm: $(once chrome warm)"; done | tee /tmp/cold.txt
python3 -I - <<'PY'
import collections, statistics
d = collections.defaultdict(list)
for l in open('/tmp/cold.txt'):
    k, v = l.strip().split(': '); a, b = map(int, v.split()); d[k].append((a, b))
for k, v in sorted(d.items()): print(f"{k:14} {len(v)} times: the page is asked for after {statistics.median(x[0] for x in v):.0f} ms, painted after {statistics.median(x[1] for x in v):.0f} ({min(x[1] for x in v)} to {max(x[1] for x in v)})")
PY
echo '--- what a cold start does with the disk'; pkill -9 -x hemo; sleep 1; /tmp/evict $B > /dev/null; (sudo fs_usage -w -f filesys,diskio -t 6 hemo > /tmp/fs.txt 2>/dev/null) & sleep 2; open -a $A http://127.0.0.1:8772/start; sleep 6; pkill -9 -x hemo
python3 -I - <<'PY'
import collections, re
size, n = collections.Counter(), collections.Counter()
for l in open('/tmp/fs.txt', errors='replace'):
    m = re.match(r'(\S+)\s+(RdData|PgIn|WrData|PgOut|RdMeta)\S*\s.*?B=0x([0-9a-f]+)\s+(\S+)\s+(.*?)\s+([0-9.]+) W', l)
    if m: k = (m[2], 'our program' if 'MacOS/hemo' in m[5] else 'our copy' if '/running/' in m[5] else m[5].replace('/..namedfork/rsrc', '')[-60:]); size[k] += int(m[3], 16); n[k] += 1
for k, s in size.most_common(14): print(f'  {k[0]} {k[1]}: {s / 1e6:.1f} MB in {n[k]} pieces')
PY
cp /tmp/fs.txt out/fs.txt; kill $see; rm -rf /tmp/m "$H" /tmp/c-cold; true
