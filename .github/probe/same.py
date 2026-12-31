# same.py LIVE COPY: each file that a program had (LIVE) beside what the disk itself had at that moment (COPY): the same, an older one, not there yet, or damaged: zeros where there was something else.
import os, sys
live, copy = sys.argv[1:]; same = []; older = []; missing = []; bad = []
def read(p):
    try: return open(p, 'rb').read()
    except OSError: return None
for d, _, names in os.walk(live):
    for n in names:
        p = os.path.join(d, n); r = os.path.relpath(p, live); a = read(p); b = read(os.path.join(copy, r))
        if not a: continue
        if b is None: missing.append(r); continue
        if a == b: same.append(r); continue
        # Zeros at the end or from somewhere on, where the program had something.
        end = len(b.rstrip(b'\0')); k = next((i for i in range(0, min(len(a), len(b)), 512) if a[i:i + 512] != b[i:i + 512]), None)
        if len(b) and end == 0 or k is not None and b[k:k + 512].count(0) == len(b[k:k + 512]) and a[k:k + 512].count(0) != len(a[k:k + 512]): bad.append('%s (%d bytes, %s)' % (r, len(b), 'all zeros' if end == 0 else 'zeros from %d on' % k))
        else: older.append(r)
print('%d the same, %d older, %d not there yet, %d DAMAGED%s' % (len(same), len(older), len(missing), len(bad), ': ' + ', '.join(bad[:30]) if bad else ''))
if '-v' in os.environ.get('SAME', ''): print('older: %s | not there: %s' % (', '.join(older[:20]), ', '.join(missing[:20])))
