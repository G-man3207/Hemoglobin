#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; sysctl -n machdep.cpu.brand_string hw.ncpu | tr '\n' ' '; echo
for w in old trial; do rm -rf /tmp/f-$w; mkdir /tmp/f-$w; ditto -xk /tmp/$w.zip /tmp/f-$w; echo "  $w is $(/tmp/f-$w/Hemoglobin.app/Contents/MacOS/hemo --version), $(stat -f %z /tmp/f-$w/Hemoglobin.app/Contents/MacOS/hemo) bytes"; done
for i in 1 2 3 4 5 6 7 8 9 10; do echo "<!doctype html><meta charset=utf-8><title>Page $i</title><h1>Page $i</h1><p>Grüße, 日本語 😀<button>Go</button>" > site/p$i.html; done
all() { for p in $(pgrep -x hemo); do sudo footprint -p $p 2> /dev/null | grep -m1 -o 'Footprint: [0-9.]* [KMG]B'; done | awk '{ n += $2 * ($3 == "KB" ? 1 / 1024 : $3 == "GB" ? 1024 : 1) } END { printf "%.1f", n }'; }
for r in $(seq ${SIZES:-3}); do for w in $([ $((r % 2)) = 1 ] && echo old trial || echo trial old); do rm -rf "$H"; A=/tmp/f-$w/Hemoglobin.app; open -a $A; sleep 9; s=$(all); open -a $A $U/p1.html; sleep 9; s+=" $(all)"
  for i in 2 3 4 5 6 7 8 9 10; do open -a $A $U/p$i.html; sleep 0.8; done; sleep 9; s+=" $(all)"; hands key 18 cmd; sleep 50; s+=" $(all) of $(pgrep -x hemo | wc -l | tr -d ' ') processes"; echo "  $w, round $r, MB at the start, with a page, with ten, a minute later: $s"; hands key 12 cmd wait 2000; pkill -x hemo; sleep 1.5; done; done
speed() { perl -e 'alarm 400; exec @ARGV' /tmp/f-$1/Hemoglobin.app/Contents/MacOS/hemo --session s$1$2 --once open "https://browserbench.org/Speedometer3.1/?iterationCount=${N:-5}&startAutomatically" then wait script=benchmarkClient._hasResults 350000 then eval 'JSON.stringify(Object.fromEntries(Object.entries(benchmarkClient.metrics).filter(x => !x[0].startsWith("Iteration") && !x[0].includes("/")).map(x => [x[0], x[1].mean])))' > /tmp/speed-$1-$2.txt 2>&1; }
for r in $(seq ${ROUNDS:-5}); do for w in $([ $((r % 2)) = 1 ] && echo old trial || echo trial old); do speed $w $r; done; echo "  Speedometer, round $r: $(for w in old trial; do printf '%s %s  ' $w "$(grep -oE 'Score[^,}]*' /tmp/speed-$w-$r.txt | tail -1 | grep -oE '[0-9.]+$' | cut -c1-5)"; done)"; done
python3 -I - <<'PY'
import glob, json, statistics as st
d = {}
for f in sorted(glob.glob('/tmp/speed-*.txt')):
    t = open(f).read(); i = t.rfind('"{'); b = f.split('-')[1]
    if i < 0: print('  no result', f, t[-200:]); continue
    for k, v in json.loads(json.loads(t[i:t.rfind('}"') + 2])).items(): d.setdefault(k, {}).setdefault(b, []).append(v)
for k, v in d.items():
    if len(v) == 2: a, b = st.median(v['old']), st.median(v['trial']); print(f"  {k:42s} old {a:8.2f}  trial {b:8.2f}  {(b / a - 1) * 100:+5.1f} %")
PY
rm -rf /tmp/f-old /tmp/f-trial "$H"; true
