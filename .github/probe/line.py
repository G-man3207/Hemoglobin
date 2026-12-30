# line.py CSV ROLES OUT: from what `xperf -a dumper` says of switched threads: how long each thread of the processes in ROLES runs in a second, and into OUT when each of the busy ones ran, in order, for the middle 150 ms; 40 of them on the output.
import collections, re, sys
csv, roles, out = sys.argv[1:]; who = dict(l.split() for l in open(roles)); on, runs, names = {}, [], None
for l in open(csv, encoding='utf-8', errors='replace'):
    f = [x.strip() for x in l.split(',')]
    if f[0] != 'CSwitch': continue
    if names is None or not re.match(r'^\d+$', f[1]): names = f; at = {n: i for i, n in enumerate(f)}; cpu = at.get('CPU'); new, old = at.get('New TID'), at.get('Old TID'); pn, po = at.get('New Process Name ( PID)'), at.get('Old Process Name ( PID)'); continue
    t, c = int(f[1]), f[cpu]; was = on.pop(c, None)
    if was: runs.append((was[0], t, was[1], was[2], c))
    p = re.search(r'\(\s*(\d+)\)', f[pn]); p = p[1] if p else '0'
    on[c] = (t, p, f[new])
if not runs: print('no switches', names); sys.exit()
runs.sort(); first, last = runs[0][0], runs[-1][1]; took = collections.Counter(); times = collections.Counter()
for a, b, p, t, c in runs: took[p, t] += b - a; times[p, t] += 1
idle = took.pop(('0', '0'), 0)
print('%.0f ms, the processors %.0f %% busy' % ((last - first) / 1000, 100 * sum(took.values()) / (sum(took.values()) + idle or 1)))
per = 1e6 / (last - first); short = {}; kinds = collections.Counter()
for (p, t), v in took.most_common(400):
    if p not in who: continue
    kinds[who[p]] += 1; name = who[p] + ('' if kinds[who[p]] == 1 else str(kinds[who[p]])); short[p, t] = name
    if v * per > 3000: print('  %-12s %5.0f ms a second, %5.0f times' % (name, v * per / 1000, times[p, t] * per))
others = sum(v for (p, t), v in took.items() if p not in who); print('  %-12s %5.0f ms a second' % ('others', others * per / 1000))
busy = {k for k, n in short.items() if took[k] * per > 3000}; mid = (first + last) // 2; lines = []; open_ = {}
for a, b, p, t, c in runs:
    if (p, t) not in busy or b < mid or a > mid + 150000: continue
    n = short[p, t]; was = open_.get(n)
    # A thread that is off for a moment only goes on.
    if was and a - was[1] < 25: was[1] = b
    else: open_[n] = x = [a, b, n]; lines.append(x)
def say(l): return '%8.2f %8.2f %6.2f %s' % ((l[0] - mid) / 1000, (l[1] - mid) / 1000, (l[1] - l[0]) / 1000, l[2])
open(out, 'w').write('\n'.join(map(say, lines)) + '\n')
print('     from       to   took'); print('\n'.join(say(l) for l in lines if l[0] < mid + 40000 and not (l[2].startswith('dwm') and l[1] - l[0] < 200)))
