#!/bin/bash
mkdir -p out; F=/System/Library/Fonts; python3 - <<'P' | tee out/stat.txt
import struct, glob, os
u = lambda x, o, f='H': struct.unpack_from('>' + f, x, o)[0]
for p in sorted(glob.glob('/System/Library/Fonts/**/*.[to]t[fc]', recursive=True)) + glob.glob('/System/Library/PrivateFrameworks/FontServices.framework/Resources/**/*.tt[fc]', recursive=True):
    with open(p, 'rb') as f:
        d = f.read(4096); starts = [u(d, 12 + 4 * i, 'I') for i in range(min(u(d, 8, 'I'), 40))] if d[:4] == b'ttcf' else [0]
        for k, at in enumerate(starts):
            f.seek(at); h = f.read(12); n = u(h, 4); e = f.read(16 * n); t = {e[16 * i:16 * i + 4].decode('latin1'): (u(e, 16 * i + 8, 'I'), u(e, 16 * i + 12, 'I')) for i in range(n)}
            if 'trak' in t or 'STAT' in t or 'hvgl' in t: print(os.path.basename(p), k, 'trak' if 'trak' in t else '-', 'STAT' if 'STAT' in t else '-', 'fvar' if 'fvar' in t else '-', ' '.join(f'{a}:{b[1]}' for a, b in t.items()) if 'PingFang' in p and k < 40 else '')
P
true
