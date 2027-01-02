#!/usr/bin/env python3
"""stands.py OUT [SECONDS]: as root on Linux: looks ten times a second where the first thread of each browser of ours stands (its own process, not its pages), and writes into OUT whenever it does not come back to
its wait for so long (0.7 s): from when, for how long, and what was seen meanwhile: running (R), or the system call by its number with the place in the kernel, D for the disk. Every ten seconds one line for each
browser with a letter for each look: `.` waits as it should, `r` runs, `d` disk, `s` another call. If it runs for more than 1.5 s, gdb says once where, if there is one and the program has names.
Every 20 seconds also what lies behind its shared memory (`SHEETS`): how many files it has open and how much is in them, how many regions of such files are mapped and how much of those the browser touched itself, how
much of that belongs to files that nobody has open any more, and the sizes of the largest ones."""
import collections, glob, os, subprocess, sys, time
out = open(sys.argv[1], 'w', buffering=1); least = float(sys.argv[2]) if len(sys.argv) > 2 else .7
WAITS = {'232', '281', '441', '22', '73', '7', '271'} # epoll_wait, epoll_pwait, epoll_pwait2, on ARM epoll_pwait and ppoll; poll, ppoll
at = {}; asked = collections.Counter()
def rd(f):
    try: return open(f).read()
    except OSError: return ''
def browsers():
    for p in os.listdir('/proc'):
        if not p.isdigit(): continue
        c = rd(f'/proc/{p}/cmdline')
        # A private window is a browser of its own: `hemo --session  --private --profile default`.
        if 'bin/hemo\0' in c and '--page' not in c and '--private' not in c and 'plugin\0add' not in c and 'http' in c or c.startswith('hemo\0--session\0') and '--private' in c: yield p
def sheets(p):
    behind, open_ = {}, set()
    for f in glob.glob(f'/proc/{p}/fd/*'):
        try:
            if os.readlink(f).startswith('/memfd:'): s = os.stat(f); behind[s.st_ino] = s.st_blocks * 512 / 2**20; open_.add(s.st_ino)
        except OSError: pass
    mapped, name = [], None
    for l in rd(f'/proc/{p}/smaps').splitlines():
        w = l.split()
        if '-' in w[0] and len(w) >= 5: name = (int(w[4]), w[5]) if len(w) > 5 and w[5].startswith('/memfd:') else None; size = 0
        elif name and w[0] == 'Size:': size = int(w[1]) / 1024
        elif name and w[0] == 'Rss:': mapped.append((int(w[1]) / 1024, size, name[0] in open_, name[1]))
    big = lambda x: ' '.join(f'{v:.0f}' for v in sorted(x, reverse=True)[:14] if v >= 1)
    lost = [m for m in mapped if not m[2]]
    return f"SHEETS {len(behind)} open with {sum(behind.values()):.0f} MB ({sum(v >= 1 for v in behind.values())} of 1 MB and more: {big(behind.values())}) | {len(mapped)} mapped, touched {sum(m[0] for m in mapped):.0f} MB | {len(lost)} mapped that nobody has open: {sum(m[0] for m in lost):.0f} MB ({big(m[0] for m in lost)})"
grown = {}
def look_inside(p, much):
    """A browser whose tabs hold so many MB of pictures: what its pages do for three seconds, what the busiest three say, and what it knows of its tabs itself (insides.py beside this file)."""
    def ticks(c): s = rd(f'/proc/{c}/stat').rpartition(') ')[2].split(); return (int(s[11]) + int(s[12]), int(s[17])) if len(s) > 17 else (0, 0)
    pages = [c for c in subprocess.run(['pgrep', '-P', p], capture_output=True, text=True).stdout.split()]
    # Around each page stands a process that only waits for it.
    pages = [d for c in pages for d in ([*subprocess.run(['pgrep', '-P', c], capture_output=True, text=True).stdout.split()] or [c])]
    a = {c: ticks(c) for c in pages}; time.sleep(3); b_ = {c: ticks(c) for c in pages}; busy = sorted(((b_[c][0] - a[c][0], b_[c][1], c) for c in pages), reverse=True)
    threads = collections.Counter(x[1] for x in busy)
    out.write(f"{time.strftime('%H:%M:%S', time.gmtime())} {p} GROWN to {much} MB of pictures: {len(pages)} pages, {sum(x[0] > 0 for x in busy)} of them worked in three seconds, threads each: {dict(threads.most_common(8))}, the busiest (ticks, threads, pid): {busy[:6]}\n")
    for _, _, c in busy[:3] + busy[len(busy) // 2:len(busy) // 2 + 2]:
        r = subprocess.run(['timeout', '2', 'strace', '-f', '-s', '12', '-e', 'trace=sendto,sendmsg,write,writev,recvfrom,read', '-p', c], capture_output=True, text=True).stderr.splitlines() if os.path.exists('/usr/bin/strace') else []
        out.write(f'   {c} said and heard {len(r)} times in two seconds: ' + ' | '.join(l[:110] for l in r[2:9]) + '\n')
    # Where it stands right then it may not show the whole of itself.
    for _ in range(8):
        r = subprocess.run(['gdb', '-batch', '-p', p, '-x', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'insides.py')], capture_output=True, text=True, timeout=120)
        if 'FRONTS' in r.stdout: break
        time.sleep(.4)
    out.write(''.join('   ' + l[:330] + '\n' for l in r.stdout.splitlines() if l.startswith(('FRONTS', 'RUNS', 'TABS', 'KINDS', 'PAGES', 'all_shown', '  '))) or f'   {r.stderr[-300:]}\n')
known, looked, weighed = [], 0, 0
while True:
    now = time.time()
    if now - looked > 1: known, looked = list(browsers()), now
    if now - weighed > 20:
        weighed = now
        for p in known: out.write(f"{time.strftime('%H:%M:%S', time.gmtime(now))} {p} {sheets(p)}\n")
        for p in known if os.environ.get('GROWN') else []:
            much = sum(int(l.split()[1]) for l in rd(f'/proc/{p}/status').splitlines() if l.startswith('RssShmem')) // 1024
            if much > grown.get(p, int(os.environ['GROWN'])): grown[p] = much * 2; look_inside(p, much)
    for p in known:
        s = rd(f'/proc/{p}/syscall').split(); state = rd(f'/proc/{p}/stat').rpartition(') ')[2][:1]
        if not state: at.pop(p, None); continue
        o = at.setdefault(p, {'line': '', 'since': None, 'seen': collections.Counter(), 'stack': '', 'told': False})
        waits = bool(s) and s[0] in WAITS and state != 'R'
        o['line'] += '.' if waits else 'd' if state == 'D' else 'r' if state == 'R' or s[:1] == ['running'] else 's'
        if waits:
            if o['since'] and now - o['since'] >= least: out.write(f"{time.strftime('%H:%M:%S', time.gmtime(o['since']))} {p} stood for {now - o['since']:.1f} s: {dict(o['seen'].most_common(6))} {o['stack']}\n")
            o.update(since=None, seen=collections.Counter(), stack='', told=False)
        else:
            o['since'] = o['since'] or now; k = 'R' if state == 'R' or s[:1] == ['running'] else f"{state}:{s[0] if s else '?'}:{rd(f'/proc/{p}/wchan')[:40]}"
            o['seen'][k] += 1
            if now - o['since'] >= least and not o['told']:
                o['told'] = True; o['stack'] = 'KERNEL ' + ' < '.join(l.split()[-1].split('+')[0] for l in rd(f'/proc/{p}/stack').splitlines()[:9])
                others = collections.Counter(rd(f'{t}/wchan')[:30] or 'runs' for t in glob.glob(f'/proc/{p}/task/*')); o['stack'] += f' OTHERS {dict(others.most_common(5))}'
            if now - o['since'] >= 1.5 and asked[p] < 2 and not o.get('gdb') == o['since']:
                o['gdb'] = o['since']; asked[p] += 1
                r = subprocess.run(['gdb', '-batch', '-p', p, '-ex', 'bt 25'], capture_output=True, text=True, timeout=60) if os.path.exists('/usr/bin/gdb') else None
                if r: out.write(f"{time.strftime('%H:%M:%S', time.gmtime(now))} {p} GDB\n" + ''.join('   ' + l[:200] + '\n' for l in r.stdout.splitlines() if l.startswith('#')))
        if len(o['line']) >= 100: out.write(f"{time.strftime('%H:%M:%S', time.gmtime(now))} {p} {o['line']}\n"); o['line'] = ''
    time.sleep(max(0, .1 - (time.time() - now)))
