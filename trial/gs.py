#!/usr/bin/env python3
"""gs.py DATA SAID...: what ran while GNOME's own main loop stood still: for each standstill of a second and more in these files of monkey.py, from DATA (perf record -a -g -k CLOCK_REALTIME): how much of that time the
first thread of each gnome-shell was on a processor, where it was (names that its libraries show, with all that they called), and which other programs had the processors."""
import collections, datetime, re, subprocess, sys
data, said = sys.argv[1], sys.argv[2:]; day = datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%d '); HZ = 49
def sec(t): return datetime.datetime.strptime(day + t, '%Y-%m-%d %H:%M:%S.%f').replace(tzinfo=datetime.timezone.utc).timestamp()
ranked = []; folded = open('gs-folded.txt', 'w')
for f in said:
    t = open(f, errors='replace').read(); g = {(a, int(x)) for l in t.split('\n') if 'the desktop itself stood' in l for a, x in re.findall(r"'(\d\d:\d\d:\d\d\.\d+)', (\d+)\]", l)}
    ranked += [(x, a, f) for a, x in g if x >= 1000]
for x, a, f in sorted(ranked, reverse=True)[:40]:
    end = sec(a); r = subprocess.run(['perf', 'script', '-i', data, '--time', f'{end - x / 1000:.3f},{end:.3f}', '-F', 'comm,pid,tid,time,ip,sym,dso'], capture_output=True, text=True, errors='replace').stdout
    who, mains, whole = collections.Counter(), {}, collections.Counter()
    for s in r.split('\n\n'):
        ls = s.strip('\n').split('\n'); m = re.match(r'\s*(.*?)\s+(\d+)/(\d+)\s+([\d.]+):', ls[0])
        if not m: continue
        comm, pid, tid = m[1], m[2], m[3]; who[comm if comm != 'gnome-shell' or pid == tid else 'gnome-shell, another thread'] += 1
        if comm == 'gnome-shell' and pid == tid:
            c = mains.setdefault(pid, [0, collections.Counter(), collections.Counter()]); c[0] += 1; names = set()
            for l in ls[1:]:
                k = re.match(r'\s*[0-9a-f]+ (.+) \((.+)\)$', l)
                if k: names.add((k[1].split('+')[0], k[2].split('/')[-1]))
            for n in names: c[1][n] += 1
            whole[pid + ';' + ';'.join(reversed([(k[1].split('+')[0] + '@' + k[2].split('/')[-1].split('.so')[0]) for k in (re.match(r'\s*[0-9a-f]+ (.+) \((.+)\)$', l) for l in ls[1:]) if k]))] += 1
            k = re.match(r'\s*[0-9a-f]+ (.+) \((.+)\)$', ls[1]) if len(ls) > 1 else None
            c[2][k[2].split('/')[-1] if k else '?'] += 1
    want = x / 1000 * HZ; folded.write(f'### {f} {a} {x} ms\n' + ''.join(f'{n} {s}\n' for s, n in whole.most_common()))
    print(f'### STOOD {f} {a} for {x} ms; who had the processors (1.0 is one of them the whole time): ' + ', '.join(f'{n} {c / want:.2f}' for n, c in who.most_common(9)))
    for pid, (n, inc, lib) in sorted(mains.items(), key=lambda m: -m[1][0]):
        print(f'###    gnome-shell {pid}: on a processor {n / want:.0%} of it; in: ' + ', '.join(f'{l} {c / n:.0%}' for l, c in lib.most_common(6)))
        if n / want > .5: print('###       ' + ', '.join(f'{s}@{l.split(".so")[0]} {c / n:.0%}' for (s, l), c in inc.most_common(70) if s != '[unknown]')[:3200])
