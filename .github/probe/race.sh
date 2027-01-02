#!/bin/bash
mkdir -p out; sw_vers -productVersion; sysctl -n machdep.cpu.brand_string hw.ncpu
curl -fsSL -o /tmp/r.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.3}/Hemoglobin-macos-arm64.zip; ditto -xk /tmp/r.zip /tmp/r; mkdir -p race-in/released; cp /tmp/r/Hemoglobin.app/Contents/MacOS/hemo race-in/released/hemo
[ -d /tmp/trial ] && mkdir -p race-in/trial && cp /tmp/trial/Hemoglobin.app/Contents/MacOS/hemo race-in/trial/hemo
chmod +x race-in/*/hemo; ls -l race-in/*/hemo; names=($(ls race-in)); n=${#names[@]}
speed() { perl -e 'alarm 400; exec @ARGV' race-in/$1/hemo --session s$1 --once open "https://browserbench.org/Speedometer3.1/?iterationCount=${N:-6}&startAutomatically" then wait script=benchmarkClient._hasResults 350000 then eval 'JSON.stringify(Object.fromEntries(Object.entries(benchmarkClient.metrics).filter(x => !x[0].startsWith("Iteration") && !x[0].includes("/")).map(x => [x[0], x[1].mean])))' > out/speed-$1-$2.txt 2>&1; }
end=$(($(date +%s) + ${MINUTES:-40} * 60)); for r in $(seq ${ROUNDS:-8}); do for k in $(seq 0 $((n - 1))); do speed ${names[$(((k + r) % n))]} $r; done; echo "round $r: $(for b in ${names[@]}; do printf '%s ' $(grep -o 'Score[^,}]*' out/speed-$b-$r.txt | tail -1 | grep -o '[0-9.]*$' | cut -c1-5); done)"; [ $(date +%s) -gt $end ] && break; done
python3 - <<'P'
import glob, json, statistics as st
d, names = {}, []
for f in sorted(glob.glob('out/speed-*.txt')):
    t = open(f).read(); i = t.rfind('"{'); b = f.split('-')[1]
    if b not in names: names.append(b)
    if i < 0: print('no result', f, t[-200:]); continue
    for k, v in json.loads(json.loads(t[i:t.rfind('}"') + 2])).items(): d.setdefault(k, {}).setdefault(b, []).append(v)
names.sort(key=lambda x: x != 'released')
print(f"{'middle | best':44s}" + ''.join(f'{x:>22s}' for x in names))
for k, v in d.items():
    best = max if k == 'Score' else min
    a = v['released']; print(f'{k:44s}' + ''.join(f"{st.median(v[x]):8.2f}{(st.median(v[x]) / st.median(a) - 1) * 100:+5.1f}{best(v[x]) :8.2f}{(best(v[x]) / best(a) - 1) * 100:+5.1f}" .rjust(26) for x in names if x in v))
P
true
