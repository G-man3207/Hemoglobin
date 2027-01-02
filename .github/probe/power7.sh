#!/bin/bash
set +u; sw_vers | tail -2 | head -1; cat > /tmp/steps.py <<'PY'
import ctypes, fcntl, os, subprocess, sys, time
way, app, new, zipped = sys.argv[1], '/Volumes/Small/Hemoglobin.app', '/Volumes/Small/Hemoglobin.app.new', '/tmp/trial.zip'
os.makedirs(new); open(new + '/zip', 'wb').write(open(zipped, 'rb').read())
subprocess.run(['/usr/bin/ditto', '-x', '-k', new + '/zip', new], check=True)
subprocess.run([new + '/Hemoglobin.app/Contents/MacOS/hemo', '--version'], check=True, stdout=subprocess.DEVNULL)
t = time.time(); n = 0
if way == 'written':
    for d, _, names in os.walk(new + '/Hemoglobin.app'):
        for x in names:
            fd = os.open(os.path.join(d, x), os.O_RDONLY); fcntl.fcntl(fd, 51); os.close(fd); n += 1
took = time.time() - t
libc = ctypes.CDLL(None, use_errno=True)
if libc.renamex_np((new + '/Hemoglobin.app').encode(), app.encode(), 2): sys.exit(f'no swap: {ctypes.get_errno()}')
t = time.time(); print(f'    {way}: {n} files in {1000 * took:.0f} ms', end='')
for at in map(float, os.environ.get('CUTS', '0 0.3 2 6').split()):
    name = f'{at:g}s'
    time.sleep(max(0, t + at - time.time())); subprocess.run(['cp', '-c', '/tmp/power.dmg', f'/tmp/cuts/{name}.dmg'], check=True)
print()
PY
for k in $(seq ${TRIES:-5}); do for way in ${WAYS:-plain written}; do rm -rf /tmp/cuts /tmp/power.dmg; mkdir /tmp/cuts; hdiutil detach -quiet -force /Volumes/Small 2> /dev/null; hdiutil create -quiet -size 300m -fs APFS -volname Small -layout NONE /tmp/power.dmg && hdiutil attach -quiet -nobrowse /tmp/power.dmg; ditto -xk /tmp/old.zip /Volumes/Small; sync; sleep 1.5; python3 /tmp/steps.py $way; hdiutil detach -quiet -force /Volumes/Small
  for f in $(for c in ${CUTS:-0 0.3 2 6}; do echo ${c}s; done); do rm -rf /tmp/mnt; mkdir /tmp/mnt; if hdiutil attach -quiet -nobrowse -readonly -mountpoint /tmp/mnt /tmp/cuts/$f.dmg 2> /dev/null; then a=/tmp/mnt/Hemoglobin.app; echo "      $f: $(ls -d /tmp/mnt/Hemoglobin* 2>/dev/null | sed 's#/tmp/mnt/##' | tr '\n' ' '), says $("$a/Contents/MacOS/hemo" --version 2>&1 | cut -c1-70), $(codesign --verify --strict --deep "$a" > /tmp/why 2>&1 && echo whole || cut -c1-110 /tmp/why)"; hdiutil detach -quiet -force /tmp/mnt; else echo "      $f: this disk can't be opened"; fi; done; done; done
rm -rf /tmp/cuts /tmp/power.dmg; true
