#!/bin/bash
. .github/probe/lab6.sh
sw=/tmp/cuts; for k in $(seq ${TRIES:-4}); do echo "--- $k"; rm -rf $sw; mkdir $sw; hdiutil detach -quiet -force /Volumes/Small 2> /dev/null; rm -f /tmp/power.dmg; hdiutil create -quiet -size 300m -fs APFS -volname Small -layout NONE /tmp/power.dmg && hdiutil attach -quiet -nobrowse /tmp/power.dmg; begin /Volumes/Small; sync; sleep 2
  cat > /tmp/cut.py <<'PY'
import os, subprocess, sys, time
app, was = '/Volumes/Small/Hemoglobin.app', os.stat('/Volumes/Small/Hemoglobin.app').st_ino
end = time.time() + 60
while time.time() < end:
    try:
        if os.stat(app).st_ino != was: break
    except OSError: pass
    time.sleep(0.001)
t = time.time()
for name, at in ('at-once', 0), ('0.2s', 0.2), ('1s', 1), ('3s', 3), ('8s', 8):
    time.sleep(max(0, t + at - time.time())); a = time.time(); subprocess.run(['cp', '-c', '/tmp/power.dmg', f'/tmp/cuts/{name}.dmg']); print(f'    {name}: copied {1000 * (a - t):.0f} ms after the swap, in {1000 * (time.time() - a):.0f} ms', flush=True)
PY
  python3 /tmp/cut.py & cutter=$!; sleep 0.5; update power; wait $cutter; echo "    the disk itself: $("$A/Contents/MacOS/hemo" --version), $(codesign --verify --strict --deep "$A" 2>&1 && echo whole)"; pkill -x hemo; sleep 1; hdiutil detach -quiet -force /Volumes/Small
  for f in at-once 0.2s 1s 3s 8s; do rm -rf /tmp/mnt; mkdir /tmp/mnt; if hdiutil attach -quiet -nobrowse -readonly -mountpoint /tmp/mnt $sw/$f.dmg; then a=/tmp/mnt/Hemoglobin.app; echo "    $f: $(ls -d /tmp/mnt/Hemoglobin* 2>/dev/null | sed 's#/tmp/mnt/##' | tr '\n' ' '), says $("$a/Contents/MacOS/hemo" --version 2>&1 | cut -c1-60), $(codesign --verify --strict --deep "$a" 2>&1 | cut -c1-120 && codesign --verify --strict --deep "$a" 2> /dev/null && echo whole)"; hdiutil detach -quiet -force /tmp/mnt; else echo "    $f: this disk can't be opened"; fi; done; done
rm -rf $sw /tmp/power.dmg "$H" $C $L; true
