# ONLY='... when:MiQuery' in the environment: also when a function with such a name ran, second by second.
# prof.py DUMP ROLES SECONDS NAME OUT: what the lines SampledProfile of `xperf -a dumper` say, in ms of the processor a second: by role, by library in each role, and the functions of ours. All of them go to OUT/NAME.functions
import collections, os, re, sys
dump, roles, seconds, name, out = sys.argv[1:]; seconds = float(seconds)
role = dict(l.split(None, 1) for l in open(roles)); role = {k: v.strip() for k, v in role.items()}
by, libs, funs, threads = collections.Counter(), collections.Counter(), collections.Counter(), collections.Counter()
head, whole = None, 0
when = re.search(r'when:(\S+)', os.environ.get('ONLY', '')); times, busy = collections.Counter(), collections.Counter()
for l in open(dump, encoding='utf-8', errors='replace'):
    if 'SampledProfile' not in l[:40]: continue
    f = [x.strip() for x in l.split(',')]
    if f[0] != 'SampledProfile': continue
    if head is None: head = {x: i for i, x in enumerate(f)}; print('  columns:', ', '.join(f)); continue
    # SampledProfile, TimeStamp, Process Name ( PID), ThreadID, PrgrmCtr, CPU, ThreadStartImage!Function, Image!Function, Count, SampledProfile type
    m = re.search(r'\(\s*(\d+)\)', f[2]); pid = m[1] if m else '?'; n = 1
    try: n = int(f[8])
    except (ValueError, IndexError): pass
    whole += n; r = role.get(pid)
    if not r: continue
    what = f[7]; lib = what.split('!')[0]
    by[r] += n; libs[r, lib] += n; threads[r, f[3], f[6]] += n; funs[r, what] += n
    if when and r == 'page': at = int(f[1]) // 1000000; busy[at] += n; times[at] += n if when[1] in what else 0
ms = lambda n: n / seconds
print('  %.0f ms a second in all, of these processes %.0f: %s' % (ms(whole), ms(sum(by.values())), ', '.join('%s %.0f' % (r, ms(n)) for r, n in by.most_common())))
print('  by library:', ', '.join('%s %s %.0f' % (r, lib, ms(n)) for (r, lib), n in libs.most_common(16)))
print('  by thread:', ', '.join('%s %s %s %.0f' % (r, t, w[-40:], ms(n)) for (r, t, w), n in threads.most_common(12)))
all = sorted(funs.items(), key=lambda x: -x[1])
open('%s/%s.functions' % (out, name), 'w', encoding='utf-8').write(''.join('%.1f %s %s\n' % (ms(n), r, w) for (r, w), n in all))
for (r, w), n in all[:45]: print('    %6.1f  %-8s %s' % (ms(n), r, w[:170]))
if when: print('  %s in the page, ms in each second (and all of the page):' % when[1], ' '.join('%d:%d(%d)' % (t, times[t], busy[t]) for t in sorted(busy)))
