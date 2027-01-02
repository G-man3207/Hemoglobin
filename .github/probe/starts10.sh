#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/start9 $P/start9.m 2>&1 | grep -A3 error; all=${WHO:-trial 0.8.1 0.8.0 0.7.4}
for w in $all; do [ -f /tmp/$w.zip ] || curl -fsSL -o /tmp/$w.zip https://github.com/G-man3207/Hemoglobin/releases/download/v$w/Hemoglobin-macos-arm64.zip; rm -rf /tmp/m-$w; mkdir /tmp/m-$w; ditto -xk /tmp/$w.zip /tmp/m-$w; echo "  $w is $(/tmp/m-$w/Hemoglobin.app/Contents/MacOS/hemo --version)"; done; K="$HOME/Library/Caches/hemo"; rm -rf "$H" "$H".* "$K" "$K".*; : > /tmp/all.txt
away() { hands key 12 cmd; for i in $(seq 60); do [ "$(pgrep -x hemo | wc -l | tr -d ' ')" = 0 ] && break; sleep 0.1; done; pkill -9 -x hemo; sleep 1; }
for n in $(seq 0 ${TURNS:-15}); do order=$all; for i in $(seq $((n % $(wc -w <<< "$all")))); do order=$(echo $order | awk '{ for (i = 2; i <= NF; i++) printf "%s ", $i; print $1 }'); done
  for w in $order; do for what in page link; do [ -d "$H.$w" ] && mv "$H.$w" "$H"; rm -rf "$K"; [ -d "$K.$w" ] && mv "$K.$w" "$K"; u=; [ $what = link ] && u=http://127.0.0.1:8765/second.html; r=$(/tmp/start9 30 open -a /tmp/m-$w/Hemoglobin.app $u); echo "$n $w $what ${r%% *}" >> /tmp/all.txt; sleep 1; away; mv "$H" "$H.$w"; mv "$K" "$K.$w"; done; done; done
python3 - <<'PY'
import statistics as s
d = {}
for l in open('/tmp/all.txt'):
    n, w, what, ms = l.split()
    if n != '0' and ms.isdigit(): d.setdefault((what, w), []).append(int(ms))
for (what, w), v in sorted(d.items()): print(f"  {'the start page' if what == 'page' else 'with a link'}, {w}: {len(v)} starts, {s.median(v):.0f} ms ({min(v)} to {max(v)}), longer than 0.9 s: {sum(x > 900 for x in v)}")
PY
rm -rf /tmp/m-* "$H" "$H".* "$K".*; true
