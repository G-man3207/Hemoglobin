#!/bin/bash
mkdir -p out; python3 - <<'P' | tee out/faces.txt
import struct, glob, os
u = lambda x, o, f='H': struct.unpack_from('>' + f, x, o)[0]
known = 'head hhea hmtx maxp OS/2 name post cmap loca glyf kern CFF  GSUB GPOS GDEF fvar avar gvar HVAR CBDT CBLC sbix COLR CPAL MVAR vhea vmtx VORG MATH BASE morx trak CFF2'; known = [known[i:i + 4] for i in range(0, 0)] or ['head', 'hhea', 'hmtx', 'maxp', 'OS/2', 'name', 'post', 'cmap', 'loca', 'glyf', 'kern', 'CFF ', 'GSUB', 'GPOS', 'GDEF', 'fvar', 'avar', 'gvar', 'HVAR', 'CBDT', 'CBLC', 'sbix', 'COLR', 'CPAL', 'MVAR', 'vhea', 'vmtx', 'VORG', 'MATH', 'BASE', 'morx', 'trak', 'CFF2', 'STAT']
for p in sorted(glob.glob('/System/Library/Fonts/**/*.tt[fc]', recursive=True) + glob.glob('/System/Library/Fonts/**/*.ot[fc]', recursive=True), key=os.path.getsize, reverse=True)[:34]:
    d = open(p, 'rb').read(4096); starts = [u(d, 12 + 4 * i, 'I') for i in range(min(u(d, 8, 'I'), 60))] if d[:4] == b'ttcf' else [0]; f = open(p, 'rb'); seen, out = {}, []
    for at in starts:
        f.seek(at); h = f.read(12); e = f.read(16 * u(h, 4)); t = {e[i:i + 4].decode('latin1'): (u(e, i + 8, 'I'), u(e, i + 12, 'I')) for i in range(0, len(e), 16)}; own = sum(n for k, (o, n) in t.items() if k in known); big = max(t.items(), key=lambda x: x[1][1])
        f.seek(t['name'][0]); m = f.read(t['name'][1]); nm = next((m[u(m, 4) + u(m, 16 + 12 * i):][:u(m, 14 + 12 * i)] for i in range(u(m, 2)) if u(m, 12 + 12 * i) == 4), b'').replace(b'\0', b'').decode('latin1', 'replace')[:28]
        out.append(f"{own / 1e6:.1f} {nm}{' (' + big[0] + ' of ' + str(seen[big[1][0]]) + ')' if big[1][0] in seen else ''}"); seen.setdefault(big[1][0], len(out) - 1)
    print(f"{os.path.getsize(p) / 1e6:.1f} MB {os.path.basename(p)}: {'; '.join(out)}"[:900])
P
true
