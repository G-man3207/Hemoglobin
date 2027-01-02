import glob, os, struct, sys
LEAST = 3_000_000
KNOWN = "headhheahmtxmaxpOS/2namepostcmaplocaglyfkernCFF GSUBGPOSGDEFfvaravargvarHVARCBDTCBLCsbixCOLRCPALMVARvheavmtxVORGMATHBASEmorxtrakfpgmprepcvt gaspcvarhvgl"; KNOWN = {KNOWN[i:i + 4] for i in range(0, len(KNOWN), 4)} | {'CFF2', 'STAT'}
for f in sorted(set(q for a in sys.argv[1:] for q in glob.glob(a + '/**/*.*', recursive=True))):
    if f[-4:].lower() not in ('.ttf', '.otf', '.ttc', '.otc') or os.path.getsize(f) < LEAST: continue
    d = open(f, 'rb').read(); u = lambda k, a: struct.unpack_from('>' + k, d, a)[0] if a + struct.calcsize('>' + k) <= len(d) else 0
    starts = [u('I', 12 + 4 * i) for i in range(u('I', 8))] if d[:4] == b'ttcf' else [0]; out = {}
    for k, s in enumerate(starts):
        T = {d[s + 12 + 16 * i:s + 16 + 16 * i].decode('latin1'): (u('I', s + 20 + 16 * i), u('I', s + 24 + 16 * i)) for i in range(u('H', s + 4))}
        n = T.get('name', (0, 0))[0]; name = next((d[n + u('H', n + 4) + u('H', n + 6 + 12 * i + 10):][:u('H', n + 6 + 12 * i + 8)].decode('utf-16-be', 'replace') for i in range(u('H', n + 2)) if u('H', n + 6 + 12 * i) == 3 and u('H', n + 6 + 12 * i + 6) == 4 and u('H', n + 6 + 12 * i + 4) & 0x3FF == 9), '?')
        o = T.get('OS/2', (0, 0))[0]; says = u('H', o) >= 2 and u('h', o + 86) > 0 and u('h', o + 88) > 0; gone = 0; kind = '-'
        if T.get('hvgl', (0, 0))[1]:
            kind = 'hvgl'; a, l = T['hvgl']; v = lambda p: struct.unpack_from('<I', d, a + p)[0]; index, parts = v(12), v(8); gone = v(index + 4 * parts) - v(index)
        elif T.get('CFF ', (0, 0))[1]:
            kind = 'CFF'; a, l = T['CFF ']
            def index(p):
                c = u('H', p)
                if c == 0: return 0, p + 2, p + 2
                z = d[p + 2]; at = lambda i: int.from_bytes(d[p + 3 + i * z:p + 3 + i * z + z], 'big'); b = p + 2 + (c + 1) * z; return c, b + 1, b + at(c)
            _, _, e = index(a + d[a + 2]); _, b, e2 = index(e); top = d[b:e2]; i = 0; st = []; off = {}
            while i < len(top):
                c = top[i]; i += 1
                if c <= 21:
                    op = c
                    if c == 12: op = 1200 + top[i]; i += 1
                    off[op] = st; st = []
                elif c == 28: st.append(struct.unpack_from('>h', top, i)[0]); i += 2
                elif c == 29: st.append(struct.unpack_from('>i', top, i)[0]); i += 4
                elif c == 30:
                    while top[i] & 15 != 15 and top[i] >> 4 != 15: i += 1
                    i += 1; st.append(0)
                elif c <= 246: st.append(c - 139)
                elif c <= 250: st.append((c - 247) * 256 + top[i] + 108); i += 1
                elif c <= 254: st.append(-(c - 251) * 256 - top[i] - 108); i += 1
            if 17 in off: _, cb, ce = index(a + off[17][0]); gone = ce - cb
        elif T.get('CFF2', (0, 0))[1]: kind = 'CFF2'; gone = T['CFF2'][1]
        elif T.get('glyf', (0, 0))[1]: kind = 'glyf'; gone = T['glyf'][1]
        color = any(t in T for t in ('CBDT', 'sbix', 'COLR')); lean = sum(l for t, (a, l) in T.items() if t in KNOWN) - gone
        is_lean = says and not color and gone >= LEAST; alone = sum(l for a, l in T.values())
        out.setdefault((kind, is_lean, says, color, 'VORG' in T, 'vmtx' in T, 'gvar' in T), []).append((lean if is_lean else alone, name, k))
    print(f'{os.path.getsize(f) / 1e6:6.1f} MB {os.path.basename(f)}, {len(starts)} fonts')
    for (kind, is_lean, says, color, vorg, vmtx, gvar), all_ in out.items(): print(f"          {'LEAN' if is_lean else 'whole'} {kind}{'' if says else ', no heights'}{', colour' if color else ''}{', VORG' if vorg else ', vmtx' if vmtx else ''}{', gvar' if gvar else ''}: " + '; '.join(f'{l / 1e6:.1f} MB {n}' for l, n, k in all_[:5]) + (f' and {len(all_) - 5} more' if len(all_) > 5 else ''))
