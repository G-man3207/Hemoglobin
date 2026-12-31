# whole.py FOLDER: each file there beside the one of big.py: how long, how many of its blocks of 4 KB are right, zeros or something else, and where the first wrong one is.
import hashlib, os, sys
def piece(k): return b''.join(hashlib.sha256(b'%d %d' % (k, i)).digest() for i in range(2048))
ALL = [piece(k) for k in range(64)]; out = []
for n in sorted(os.listdir(sys.argv[1])):
    f = os.path.join(sys.argv[1], n)
    if n.lower() == 'desktop.ini' or not os.path.isfile(f): continue
    size = os.path.getsize(f); right = zeros = other = 0; first = None
    try:
        with open(f, 'rb') as d:
            i = 0
            while True:
                b = d.read(65536)
                if not b: break
                want = b'%08d' % i + ALL[i % 64][8:]
                for j in range(0, len(b), 4096):
                    x = b[j:j + 4096]
                    if x == want[j:j + len(x)]: right += 1; continue
                    if first is None: first = i * 65536 + j
                    if x.count(0) == len(x): zeros += 1
                    else: other += 1
                i += 1
        out.append('%s: %.1f MB, %s' % (n, size / 1048576, 'WHOLE' if size == 200 << 20 and not zeros and not other else '%.1f MB right, %.1f MB zeros, %.1f MB something else%s' % (right / 256, zeros / 256, other / 256, '' if first is None else ', wrong from %.1f MB on' % (first / 1048576))))
    except OSError as e: out.append('%s: %.1f MB, cannot be read: %s' % (n, size / 1048576, e))
print(' | '.join(out) or 'nothing')
