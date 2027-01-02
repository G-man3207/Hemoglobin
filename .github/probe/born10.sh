#!/bin/bash
. .github/mac-tools.sh; set +u; A=/tmp/Born.app; mkdir -p $A/Contents/MacOS
clang -O1 -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -Wl,-platform_version,macos,15.0,15.5 -o $A/Contents/MacOS/born .github/probe/born10.m 2>&1 | grep -A3 error
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.hemoglobin.born</string><key>CFBundleName</key><string>Born</string><key>CFBundleExecutable</key><string>born</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleURLTypes</key><array><dict><key>CFBundleURLName</key><string>web</string><key>CFBundleURLSchemes</key><array><string>http</string><string>https</string></array></dict></array></dict></plist>' > $A/Contents/Info.plist
codesign --force --sign - $A 2>&1 | tail -1; : > /tmp/born.txt
start() { python3 -c 'import time; print(time.time() * 1000, end="")' > /tmp/born.at; echo -n "$1 " >> /tmp/born.txt; if [ $1 = path ]; then $A/Contents/MacOS/born; else open -a $A $2; fi; for i in $(seq 60); do pgrep -x born > /dev/null || break; sleep 0.1; done; sleep 0.5; }
for i in $(seq 0 ${TURNS:-12}); do start plain; start link http://127.0.0.1:8765/second.html; start path; done
sed 's/^/    /' /tmp/born.txt
python3 - <<'PY'
import re, statistics as s
d = {}
for l in list(open('/tmp/born.txt'))[3:]:
    k = l.split()[0]; x = {a: float(b) for a, b in re.findall(r'(\w+)=([\d.]+)(?: |$)', l)}
    d.setdefault(k, []).append(x)
for k, all in d.items():
    for name, f in (('the window opens', lambda x: x.get('queue')), ('the address comes', lambda x: x.get('link')), ('the launch is over', lambda x: x.get('did')), ('from the window to the end of the launch', lambda x: x['did'] - x['queue'] if 'did' in x and 'queue' in x else None)):
        v = [f(x) for x in all if f(x) is not None]
        if v: print(f'  {k}: {name}: {s.median(v):.0f} ms ({min(v):.0f} to {max(v):.0f}), {len(v)} of {len(all)}')
PY
rm -rf $A; true
