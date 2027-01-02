#!/bin/bash
python3 - <<'PY'
import os, subprocess
subprocess.run('rm -rf /tmp/older; mkdir /tmp/older; ditto -xk /tmp/trial.zip /tmp/older', shell=True, check=True)
f = '/tmp/older/Hemoglobin.app/Contents/MacOS/hemo'; b = open(f, 'rb').read(); v = subprocess.run([f, '--version'], capture_output=True, text=True).stdout.split()[-1].encode()
print('it was', v, 'at', b.count(v), 'places'); open(f, 'wb').write(b.replace(v, b'0.4.0'))
subprocess.run('codesign -d --entitlements /tmp/rights.plist --xml /tmp/older/Hemoglobin.app; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist /tmp/older/Hemoglobin.app; cd /tmp/older; ditto -c -k --keepParent Hemoglobin.app /tmp/older.zip', shell=True)
PY
export TRIAL=/tmp/older.zip; . .github/probe/update.sh
