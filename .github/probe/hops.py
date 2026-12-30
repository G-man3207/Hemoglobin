# hops.py CSV ROLES EACH OUT: from what `xperf -a dumper` says of threads, what happened after each input of felt.exe (EACH has how long each took to be seen, in ms): which thread woke when, by whom, and ran for how long.
# Says three inputs of middling length in full, and for all of them the middle of when each thread began and how long it ran until the change was seen. OUT.gz: the lines themselves around the inputs, to read them anew.
import bisect, collections, gzip, re, statistics as st, sys
csv, roles, each, out = sys.argv[1:]; who = dict(l.split() for l in open(roles)); each, when = zip(*((float(x) for x in l.split()) for l in open(each))); heads, cols, runs, on, wakes = {}, {}, [], {}, []
pid = lambda s: (re.search(r'\(\s*(-?\d+)\)', s) or [0, '0'])[1]
felt = None
for l in open(csv, encoding='utf-8', errors='replace'):
    f = [x.strip() for x in l.split(',')]
    if f[0] not in ('CSwitch', 'ReadyThread'): continue
    if f[0] not in heads and not re.match(r'^\d+$', f[1]): heads[f[0]] = l.strip(); cols[f[0]] = {n: i for i, n in enumerate(f)}; continue
    c = cols[f[0]]; t = int(f[1])
    if f[0] == 'CSwitch':
        cpu = f[c['CPU']]; was = on.pop(cpu, None)
        if was: runs.append((was[0], t, was[1], was[2], cpu))
        name = f[c['New Process Name ( PID)']]; p = pid(name); on[cpu] = (t, p, f[c['New TID']])
        if name.startswith('felt.exe'): felt = p
    else:
        # The one that wakes comes first in some versions and last in others: `Rdy` is the one that gets ready.
        a = [i for n, i in c.items() if 'Process Name' in n]; b = [i for n, i in c.items() if n.endswith('TID') or n.endswith('ThreadID')]
        rdy = [i for n, i in c.items() if n.startswith('Rdy') and 'Process Name' in n]; ra = rdy[0] if rdy else a[1]; wa = [i for i in a if i != ra][0]
        rb = min((i for i in b if i > ra), default=b[-1]); wb = min((i for i in b if i > wa), default=b[0])
        wakes.append((t, pid(f[wa]), f[wb], pid(f[ra]), f[rb]))
for k, v in heads.items(): print('   ', re.sub(r'\s+', ' ', v)[:300])
runs.sort(); wakes.sort(); print('%d runs, %d wakes, felt.exe is %s' % (len(runs), len(wakes), felt))
ours = {p for p, r in who.items() if r not in ('dwm', 'csrss')}; both = ours | {p for p, r in who.items() if r == 'csrss'}
def begins(waker, woken):
    at, last = [], -10**9
    for t, wp, wt, rp, rt in wakes:
        if wp == felt and rp in woken:
            if t - last > 100000: at.append(t)
            last = t if t - last > 100000 else last
    return at
starts = begins(felt, both)
# Before the first one the place was clicked, with the button down and up.
print('%d inputs seen in the trace, %d by felt.exe' % (len(starts), len(each)))
# Not every turn of the wheel wakes one of ours by itself, but each wakes the thread of dwm that takes them in. felt.exe says when each was, by a clock that began at another time: by those that are seen, how much later the trace began. The times of both are in microseconds here.
when = [w * 1000 for w in when]; all_ = [t for t, wp, wt, rp, rt in wakes if wp == felt and (rp in both or who.get(rp) == 'dwm')]; far = [s - w for s in all_ for w in when]; far.sort(); fits = [(bisect.bisect(far, x + 60) - i, x) for i, x in enumerate(far)]; many, first_ = max(fits, default=(0, 0)); print('%d of them lie as felt.exe says' % many)
if many < 5: print('too few'); sys.exit()
off = st.median(x for x in far if first_ <= x <= first_ + 60); starts = [w + off for w in when]
pids = {}; tids = {}
def name(p, t):
    r = who.get(p, 'other')
    if p not in pids: pids[p] = r + (str(1 + sum(1 for q in pids if who.get(q, 'other') == r)) if r in ('page', 'renderer', 'utility') else '')
    k = tids.setdefault(p, {}); k.setdefault(t, 'abcdefghijklmnopqrstuvwxyz'[min(len(k), 25)]); return pids[p] + '.' + k[t]
at = [r[0] for r in runs]; wt = [w[0] for w in wakes]; first, long_, late = collections.defaultdict(list), collections.defaultdict(list), collections.defaultdict(list); told = []
for s, e in zip(starts, each):
    if e < 0: continue
    end = s + e * 1000; lines = []; seen = {}
    for a, b, p, t, c in runs[max(bisect.bisect(at, s) - 40, 0):bisect.bisect(at, end)]:
        if b < s or p not in who: continue
        w = next((x for x in reversed(wakes[max(bisect.bisect(wt, a) - 200, 0):bisect.bisect(wt, a)]) if x[3] == p and x[4] == t), None); n = name(p, t)
        waited = a - w[0] if w and w[0] >= s - 20 else None; by = 'felt' if w and w[1] == felt else name(w[1], w[2]) if w and w[1] in who else 'the system' if w else ''
        k = seen.setdefault(n, [a, 0, waited]); k[1] += min(b, end) - max(a, s); lines.append((a - s, b - s, n, waited, by))
    for n, (a, took, waited) in seen.items(): first[n].append((a - s) / 1000); long_[n].append(took / 1000); late[n].append(waited / 1000 if waited is not None else 0)
    told.append((e, lines))
if not told: print('nothing'); sys.exit()
mid = st.median(e for e, _ in told); print('seen after %.2f ms in the middle; how many of %d times each thread ran until then, when it began, how long it had waited for a processor, and how long it ran in all' % (mid, len(told)))
for n in sorted(first, key=lambda n: st.median(first[n])):
    if len(first[n]) * 3 >= len(told): print('  %-18s %3d   %7.3f   %6.3f   %6.3f' % (n, len(first[n]), st.median(first[n]), st.median(late[n]), st.median(long_[n])))
for e, lines in sorted(told, key=lambda x: abs(x[0] - mid))[:3]:
    print('--- one that was seen after %.2f ms' % e)
    for a, b, n, waited, by in lines:
        if b - a >= 8 or waited is not None and by and by.split('.')[0] != n.split('.')[0]: print('  %8.3f to %8.3f  %6.3f  %-16s %s' % (a / 1000, b / 1000, (b - a) / 1000, n, 'woken %.3f before by %s' % (waited / 1000, by) if waited is not None else ''))
with gzip.open(out + '.gz', 'wt') as f:
    f.write('starts %s\neach %s\n' % (starts, each)); near = lambda t: any(s - 3000 <= t <= s + 30000 for s in starts[max(bisect.bisect(starts, t) - 2, 0):bisect.bisect(starts, t) + 1])
    for a, b, p, t, c in runs:
        if near(a): f.write('r %d %d %s %s %s\n' % (a, b, p, t, c))
    for w in wakes:
        if near(w[0]): f.write('w %d %s %s %s %s\n' % w)
