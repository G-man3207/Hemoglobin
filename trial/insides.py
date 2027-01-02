# insides.py: for gdb, on a browser that runs and has names (hub-build.sh): gdb -batch -p PID -x insides.py: its windows, what runs, and for each page with a picture who it is, how large that is, when it is to be packed,
# and what keeps it from that. Times are seconds from now.
import gdb, time
gdb.execute('set pagination off')
b = None
for name in ('hemo.Browser.wait', 'hemo.ui.go_on'):
    try: gdb.execute(f'frame function {name}', to_string=True); b = gdb.selected_frame().read_var('b'); b['tabs']; break
    except (ValueError, gdb.error): b = None
f = gdb.newest_frame() if b is None else None
while f is not None:
    try:
        x = f.read_var('b')
        if 'struct Browser' in str(x.type.strip_typedefs()) or 'struct Browser' in str(x.type): b = x; break
    except (ValueError, gdb.error): pass
    f = f.older()
if b is None: raise gdb.GdbError('no frame has the browser')
if b.type.code == gdb.TYPE_CODE_PTR: b = b.dereference()
def all_(v): i = v['items']; return [i['ptr'][k] for k in range(int(i['len']))]
now = int(gdb.parse_and_eval('0') or 0) or int(time.clock_gettime(time.CLOCK_MONOTONIC) * 1e9)
far = 2**64 - 1
def at(x): x = int(x); return 'never' if x == far else f'{(x - now) / 1e9:.1f}'
print('FRONTS', *[f"window {f['id']}: active tab {f['active']}, away {f['is_away']}, behind {f['is_behind']}, beats {f['beats']}, wants_beat {f['wants_beat']}" for f in all_(b['fronts'])], sep='\n  ')
runs = all_(b['runs']); print('RUNS', len(runs), *[f"run {r['id']} tab {r['tab']} due {at(r['due'])}" for r in runs[:30]], sep='\n  ')
print('all_shown', b['all_shown'], 'guest_line', b['guest_line']['items']['len'], 'guest_calls', b['guest_calls']['items']['len'])
tabs = all_(b['tabs']); by = {int(t['page']): t for t in tabs}; live = {int(t['live']): t for t in tabs}
print('TABS', len(tabs), 'with another page to come', sum(int(t['page']) != int(t['live']) for t in tabs), 'loading', sum(bool(t['loading']) for t in tabs), 'in a row', sum(int(t['row']) != 0 for t in tabs))
pages = all_(b['pages']); shown = 0; kinds = {}
for p in pages:
    l = p['sheet']['lies']; size = int(l['across']) * (int(l['high']) + int(l['spare'])) * 4 / 2**20; n = int(p['number']); t = by.get(n) or live.get(n); a = int(p['pack_at'])
    k = ('with a picture' if size >= .5 else 'without', 'in a tab' if t else 'in none', 'spare rows' if int(l['spare']) else 'no spare rows', 'pack_at ' + ('never' if a == far else 'over' if a < now else f'in {int((a - now) / 1e9) // 15 * 15} s'), f"left {'never' if int(p['left_at']) == 0 else 'since %d min' % ((now - int(p['left_at'])) / 6e10)}", 'ahead' if p['is_ahead'] else '')
    kinds[k] = kinds.get(k, 0) + 1
print('KINDS', *[f'{v} {", ".join(x for x in k if x)}' for k, v in sorted(kinds.items(), key=lambda x: -x[1])[:24]], sep='\n  ')
print('PAGES', len(pages))
for p in pages:
    l = p['sheet']['lies']; size = int(l['across']) * (int(l['high']) + int(l['spare'])) * 4 / 2**20; n = int(p['number'])
    if size < .5: continue
    shown += 1
    if shown > 40: continue
    t = by.get(n) or live.get(n)
    print(f"  page {n} open {p['is_open']} tab {int(t['id']) if t else '-'} window {int(t['window']) if t else '-'} {'page' if n in by else 'live' if n in live else ''}: {int(l['across'])}x{int(l['high'])}+{int(l['spare'])} {size:.0f} MB, backed {int(p['sheet']['backed'])}, pack_at {at(p['pack_at'])}, left {at(p['left_at'])}, ahead {p['is_ahead']}, owes {p['owes']}, done {p['is_done']}, sees {p['sees']}")
