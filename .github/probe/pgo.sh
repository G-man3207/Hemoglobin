#!/bin/bash
mkdir -p out; sw_vers -productVersion; clang --version | head -1; sysctl -n machdep.cpu.brand_string hw.ncpu
{ cp pgo-in/hemo-darwin-arm64.profdata.xz /tmp/p.xz 2> /dev/null && echo 'the profile of a Mac'; } || curl -fsSL -o /tmp/p.xz https://github.com/G-man3207/Hemoglobin/releases/download/${PROFILE:-profile-7}/hemo-linux-aarch64.profdata.xz && python3 -c "import lzma; open('/tmp/p.profdata', 'wb').write(lzma.decompress(open('/tmp/p.xz', 'rb').read()))"; ls -l /tmp/p.profdata
mkdir -p /tmp/w; real=$(xcrun -f clang)
printf '#!/bin/sh\ncase " $* " in *" -c "*) exec %s "$@";; esac\nexec %s "$@" %s\n' "$real" "$real" "${LINK--Wl,-mllvm,-pgso-cold-code-only -Wl,-mllvm,-cgp-max-address-users-to-scan=100000}" > /tmp/w/clang; chmod +x /tmp/w/clang; cat /tmp/w/clang; export BLOOD_CC=/tmp/w/clang
/usr/bin/time -l blood build hemo.main --lto thin --pgo use=/tmp/p.profdata -o out/with > out/build-with.txt 2>&1; c=$?; echo "built with: $c"; [ $c = 0 ] || { tail -5 out/build-with.txt | cut -c1-400; unset BLOOD_CC; blood build hemo.main --lto thin --pgo use=/tmp/p.profdata -o out/with > out/build-with.txt 2>&1; echo "once more WITHOUT THE OPTION: $?"; }; grep -c 'hash mismatch\|control flow change' out/build-with.txt; tail -25 out/build-with.txt | cut -c1-200
Z=https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip
if curl -fsSL -o /tmp/r.zip $Z; then ditto -xk /tmp/r.zip /tmp/r && cp /tmp/r/Hemoglobin.app/Contents/MacOS/hemo out/without; echo "the published ${OLD:-0.6.6}"; else blood build hemo.main --lto thin -o out/without > out/build-without.txt 2>&1; echo "built without: $?"; fi
chmod +x out/with* ; ls -l out/with out/without; for b in with without; do out/$b --version; done
speed() { perl -e 'alarm 700; exec @ARGV' out/$1 --session s$1 --once open "https://browserbench.org/Speedometer3.1/?iterationCount=${N:-6}&startAutomatically" then wait script=benchmarkClient._hasResults 650000 then eval 'JSON.stringify(Object.fromEntries(Object.entries(benchmarkClient.metrics).filter(x => !x[0].startsWith("Iteration") && !x[0].includes("/")).map(x => [x[0], x[1].mean])))' > out/speed-$1-$2.txt 2>&1; }
for r in ${ROUNDS:-1 2 3 4 5}; do for b in $([ $((r % 2)) = 1 ] && echo without with || echo with without); do speed $b $r; done; done
python3 - <<'P'
import glob, json, statistics as st
d = {}
for f in sorted(glob.glob('out/speed-*.txt')):
    t = open(f).read(); i = t.rfind('"{'); b = f.split('-')[1]
    if i < 0: print('no result', f, t[-200:]); continue
    for k, v in json.loads(json.loads(t[i:t.rfind('}"') + 2])).items(): d.setdefault(k, {}).setdefault(b, []).append(v)
print(f"{'':44s}{'without':>10s}{'with':>10s}  with against without")
for k, v in d.items():
    if len(v) == 2: a, b = st.median(v['without']), st.median(v['with']); print(f"{k:44s}{a:10.2f}{b:10.2f}  {(b / a - 1) * 100:+.1f} %   {[round(x, 1) for x in v['without']]} {[round(x, 1) for x in v['with']]}")
P
mv out/with hemo; rm -f out/without; ls -l out hemo
