#!/bin/bash
mkdir -p out /tmp/bin; printf '#!/bin/sh\nexec xcrun llvm-profdata "$@"\n' > /tmp/bin/llvm-profdata; chmod +x /tmp/bin/llvm-profdata; export PATH=/tmp/bin:$PATH
sw_vers -productVersion; clang --version | head -1; which llvm-profdata; date
/usr/bin/time -l python3 tools/train.py out 2>&1 | tail -40 | cut -c1-300; date; ls -l out
python3 - <<'P'
import glob, lzma
for f in glob.glob('out/*.xz'): open('/tmp/p.profdata', 'wb').write(lzma.decompress(open(f, 'rb').read()))
P
xcrun llvm-profdata show --topn=12 /tmp/p.profdata | tail -16; xcrun llvm-profdata show --detailed-summary /tmp/p.profdata | tail -20; xcrun llvm-profdata show --all-functions /tmp/p.profdata 2>/dev/null | grep -A3 'run_quick' | head -8; shasum -a 256 out/*.xz; true
