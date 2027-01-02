import subprocess, re, sys, time
def rule(op, what):
    what = (what or '').strip()
    if op == 'mach-lookup': return f'(allow mach-lookup (global-name "{what}"))'
    if op.startswith('file-'): return f'(allow {op} (literal "{what}"))'
    if op.startswith('sysctl'): return f'(allow {op} (sysctl-name "{what}"))'
    if op.startswith('iokit-open') or op == 'iokit-set-properties': return f'(allow {op} (iokit-user-client-class "{what}"))' if 'user-client' in op or 'Client' in what else f'(allow {op})'
    if op.startswith('ipc-posix'): return f'(allow {op} (ipc-posix-name "{what}"))'
    if op.startswith('user-preference'): return f'(allow {op} (preference-domain "{what}"))'
    return f'(allow {op})'
def tries(rules, film, log):
    open('/tmp/lock.sb', 'w').write('(version 1)(deny default)' + ''.join(rules)); t = time.strftime('%Y-%m-%d %H:%M:%S')
    try: r = subprocess.run(['/tmp/chip', film], env={'LOCK': '/tmp/lock.sb', 'MOST': '6', 'HOME': '/tmp'}, capture_output=True, text=True, timeout=25); said = r.stdout
    except subprocess.TimeoutExpired as e: said = 'hangs ' + (e.stdout or b'').decode()
    ok = bool(re.search(r'one after the other: [4-6] made, 0 failed', said)); new = []
    if log and not ok:
        time.sleep(1.5); l = subprocess.run(['sudo', 'log', 'show', '--style', 'compact', '--start', t, '--predicate', 'eventMessage CONTAINS "deny"'], capture_output=True, text=True, timeout=60).stdout
        for m in re.finditer(r'Sandbox: chip\(\d+\) deny\(\d+\) (\S+)(?: (.*))?', l):
            x = rule(m[1], m[2]);
            if x not in rules and x not in new: new.append(x)
    return ok, new, said
all = {}
for film in sys.argv[1:]:
    rules = []; ok = False
    for k in range(16):
        ok, new, said = tries(rules, film, True)
        if ok or not new: break
        rules += new
    print(f'{film}: {"works" if ok else "does not work"} after {k + 1} rounds with {len(rules)} rights');
    if not ok: print('   ', said.strip().replace('\n', ' / ')[:500]); print('   ', rules[:30]); continue
    for x in list(rules):
        rest = [y for y in rules if y != x]
        if tries(rest, film, False)[0]: rules = rest
    print('    it needs:', *rules, sep='\n      '); all[film] = rules
print('all of them together:', *sorted({x for r in all.values() for x in r}), sep='\n  ')
