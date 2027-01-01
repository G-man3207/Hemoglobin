# swallow.py PORT...: the packets of the connections with these ports on this computer, both ways, go nowhere from now on, as behind a router that forgot them. Nobody hears of it. Needs pydivert (WinDivert) and an administrator.
import sys, pydivert
f = ' or '.join('tcp.SrcPort == %s or tcp.DstPort == %s' % (p, p) for p in sys.argv[1:]); n = 0
with pydivert.WinDivert(f) as w:
    print('swallows', f, flush=True)
    for p in w:
        n += 1; print(n, 'out' if p.is_outbound else 'in', len(p.raw), flush=True)
