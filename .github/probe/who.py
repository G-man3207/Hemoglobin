# who.py DUMP ROLES SECONDS NAME OUT: who calls what takes time in Windows' own libraries, or in those of ours that everybody calls (copying, memory), from the lines SampledProfile and Stack of `xperf -a dumper`: for each such sample the first frames of ours above it, in ms of the processor a second
import collections, re, sys
dump, roles, seconds, name, out = sys.argv[1:]; seconds = float(seconds)
role = dict(l.split(None, 1) for l in open(roles)); role = {k: v.strip() for k, v in role.items()}
wanted, frames, sample = {}, collections.defaultdict(list), None
for l in open(dump, encoding='utf-8', errors='replace'):
    h = l[:60].lstrip()
    if h.startswith('SampledProfile,'):
        f = [x.strip() for x in l.split(',')]
        if f[1] == 'TimeStamp': continue
        m = re.search(r'\(\s*(\d+)\)', f[2]); r = role.get(m[1] if m else '?')
        if r and (not f[7].startswith('hemo.exe!') or re.search(r'MoveSmall|SetSmall|memcpy|buf_alloc', f[7])): wanted[f[1], f[3]] = (r, f[7])
    elif h.startswith('Stack,'):
        f = [x.strip() for x in l.split(',')]
        if (f[1], f[2]) in wanted: frames[f[1], f[2]].append(','.join(f[5:]))
short = lambda w: re.sub(r'\$[0-9a-f]{20,}$', '', w).replace('hemo.exe!blood$', '').replace('hemo.exe!', '')
one, two = collections.Counter(), collections.Counter()
for k, (r, leaf) in wanted.items():
    s = frames.get(k, []); ours = [short(x) for x in s if x.startswith('hemo.exe!')]; theirs = [x for x in s if re.match(r'(ntdll|KERNELBASE|KernelBase|ucrtbase)[^!]*!', x)]
    door = theirs[-1] if theirs else '-'
    one[r, leaf, door, ' < '.join(ours[:3]) or 'nobody of ours, %d frames' % len(s)] += 1; two[r, door, ' < '.join(ours[:5]) or 'nobody of ours'] += 1
print('  %d samples outside of hemo.exe, %d with a stack' % (len(wanted), sum(1 for k in wanted if k in frames)))
with open('%s/%s.who' % (out, name), 'w', encoding='utf-8') as f:
    for (r, leaf, door, by), n in one.most_common(): f.write('%.2f %s %s | %s | %s\n' % (n / seconds, r, leaf, door, by))
for (r, door, by), n in two.most_common(60): print('    %6.2f  %-8s %-46s %s' % (n / seconds, r, door[:46], by[:260]))
