#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; K="$HOME/Library/Caches/hemo"; clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error; all=${WHO:-old trial}; n=${TABS:-24}
python3 - <<'PY'
import struct, zlib
def part(kind, d): return struct.pack('>I', len(d)) + kind + d + struct.pack('>I', zlib.crc32(kind + d))
open('site/favicon.ico', 'wb').write(b'\x89PNG\r\n\x1a\n' + part(b'IHDR', struct.pack('>IIBBBBB', 32, 32, 8, 2, 0, 0, 0)) + part(b'IDAT', zlib.compress((b'\0' + b'\xff\x00\x66' * 32) * 32)) + part(b'IEND', b''))
PY
echo '<!doctype html><title>A site</title><h1>A site</h1><p>Words.' > site/one.html
away() { events "set frontmost of $US to true" > /dev/null; hands key 12 cmd; for i in $(seq 60); do [ "$(pgrep -x hemo | wc -l | tr -d ' ')" = 0 ] && break; sleep 0.1; done; pkill -9 -x hemo; sleep 1; }
rm -rf "$H" "$H".* "$K" "$K".*; : > /tmp/all.txt
for w in $all; do rm -rf /tmp/m-$w; mkdir /tmp/m-$w; ditto -xk /tmp/$w.zip /tmp/m-$w; echo "  $w is $(/tmp/m-$w/Hemoglobin.app/Contents/MacOS/hemo --version)"; rm -rf "$H" "$K"; mkdir -p "$H/default"; echo on > "$H/default/reopens"; { echo '[Favourites]'; for i in 91 92 93 94; do echo "http://s$i.localhost:8765/one.html Pin $i"; done; echo '[Bookmarks]'; } > "$H/default/bookmarks"
  open -a /tmp/m-$w/Hemoglobin.app http://s1.localhost:8765/one.html; sleep 5; for i in $(seq 2 $n) 91 92 93 94; do open -a /tmp/m-$w/Hemoglobin.app http://s$i.localhost:8765/one.html; sleep 0.5; done; sleep 5; away; mv "$H" "$H.$w"; mv "$K" "$K.$w"; done
for n in $(seq 0 ${TURNS:-15}); do order=$all; [ $((n % 2)) = 1 ] && order=$(echo $all | awk '{ print $2, $1 }')
  for w in $order; do mv "$H.$w" "$H"; mv "$K.$w" "$K"; [ -n "$COLD" ] && { sudo purge; sleep 2; }; r=$(/tmp/start9 30 open -a /tmp/m-$w/Hemoglobin.app); echo "$n $w ${r%% *}" >> /tmp/all.txt; sleep 1.5; [ $n = 1 ] && shot "$w"; away; mv "$H" "$H.$w"; mv "$K" "$K.$w"; done; done
python3 - <<'PY'
import statistics as s
d = {}
for l in open('/tmp/all.txt'):
    n, w, ms = l.split()
    if n != '0' and ms.isdigit(): d.setdefault(w, []).append(int(ms))
for w, v in d.items(): print(f"  {w}: {len(v)} starts into its tabs, {s.median(v):.0f} ms ({min(v)} to {max(v)}): {' '.join(map(str, v))}")
PY
rm -rf /tmp/m-* "$H" "$H".* "$K" "$K".*; true
