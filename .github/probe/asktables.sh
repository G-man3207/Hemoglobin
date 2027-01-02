#!/bin/bash
mkdir -p out; sw_vers -productVersion; python3 - <<'P'
import struct, glob
f = '/System/Library/PrivateFrameworks/FontServices.framework/Resources/Reserved/PingFangUI.ttc'; d = open(f, 'rb').read(); u = lambda k, a: struct.unpack_from('>' + k, d, a)[0]
for k in range(u('I', 8)):
    s = u('I', 12 + 4 * k); T = {d[s + 12 + 16 * i:s + 16 + 16 * i].decode('latin1'): (u('I', s + 20 + 16 * i), u('I', s + 24 + 16 * i)) for i in range(u('H', s + 4))}
    n = T['name'][0]; name = next((d[n + u('H', n + 4) + u('H', n + 6 + 12 * i + 10):][:u('H', n + 6 + 12 * i + 8)].decode('utf-16-be', 'replace') for i in range(u('H', n + 2)) if u('H', n + 6 + 12 * i) == 3 and u('H', n + 6 + 12 * i + 6) == 4 and u('H', n + 6 + 12 * i + 4) == 0x409), '?')
    t = T.get('trak', (0, 0))[0]; said = 'none'
    if t:
        a = t + u('H', t + 6); c, z, q = u('H', a), u('H', a + 2), t + u('I', a + 4); sizes = [round(u('i', q + 4 * i) / 65536, 2) for i in range(z)]; said = f'sizes {sizes}: ' + '; '.join(f"{u('i', a + 8 + 8 * i) / 65536}: {[u('h', t + u('H', a + 14 + 8 * i) + 2 * j) for j in range(z)]}" for i in range(c))
    if k in (0, 4, 20, 21) or k == u('I', 8) - 1: print(k, name, ' '.join(f'{t}:{l}' for t, (a, l) in T.items())[:400]); print('    trak', said)
P
true
