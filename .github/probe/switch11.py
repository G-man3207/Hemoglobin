import json, os, shutil, subprocess as sp, time
E = os.environ.get; H = os.path.expanduser('~/Library/Application Support/hemo'); D = H + '/default'; C = os.path.expanduser('~/Library/Caches/hemo'); A = '/tmp/m/Hemoglobin.app'; HERE = '127.0.0.1:8765/says.html?'; ID = 'io.hemoglobin.hemo'
REST = float(E('REST', '16')); SIZES = {}; rest = time.sleep; now = time.time
def sh(c): return sp.run(c, shell=True, capture_output=True, text=True, timeout=90).stdout.strip()
def hands(*a): sp.run(['osascript', '-l', 'JavaScript', '.github/mac-hands.js', *map(str, a)], capture_output=True, text=True, timeout=90)
def mine(key, kind, to, where='-g'): return (f'defaults write {where} {key} {kind} {to}', f'defaults delete {where} {key}')
def menu(*names):  # of the menu bar, such as Window, Zoom
    m = f'menu bar item "{names[0]}" of menu bar 1'
    for n in names[1:-1]: m = f'menu item "{n}" of menu 1 of {m}'
    return f'''osascript -e 'tell application "System Events" to tell (first process whose name is "hemo" and background only is false) to click menu item "{names[-1]}" of menu 1 of {m}' '''
DOCK = '; killall Dock; sleep 4'
def dock(key, kind, to): a, b = mine(key, kind, to, 'com.apple.dock'); return (a + DOCK, b + DOCK)
def looks(what): return (f"""osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to {what}'; sleep 1.5""")
def reader(key): a, b = mine(key, '-bool', 'true', 'com.apple.universalaccess'); return (a + '; killall cfprefsd; sleep 1', b + '; killall cfprefsd; sleep 1')
HIDE = """osascript -e 'tell application "System Events" to set autohide menu bar of dock preferences to %s'; sleep 2"""
NIGHT = (looks('true'), looks('false'))
CASES = {
 'plain': {}, 'ask': {'files': {'reopens': 'off\n'}}, 'side': {'files': {'side': 'side 240\n'}}, 'side500bar': {'files': {'side': 'side 500 bar\n'}}, 'away': {'files': {'side': 'away 240\n'}}, 'awaybar': {'files': {'side': 'away 240 bar\n'}}, 'topbar': {'files': {'side': 'top 240 bar\n'}},
 'dark': {'files': {'look': 'dark\n'}}, 'light-on-dark': {'files': {'look': 'light\n'}, 'mac': NIGHT}, 'night': {'files': {'look': 'dark pages\n'}}, 'mac-dark': {'mac': NIGHT},
 'zoom50': {'files': {'default-zoom': '50\n'}}, 'zoom125': {'files': {'default-zoom': '125\n'}}, 'zoom200': {'files': {'default-zoom': '200\n'}}, 'zoom-kept': {'files': {'zoom': '1.5 127.0.0.1\n'}}, 'dark-one': {'files': {'dark': 'on 127.0.0.1\n', 'look': 'light\n'}},
 'places': {'files': {'places': 'off\n'}}, 'home': {'files': {'home': 'on\nhttp://127.0.0.1:8765/second.html\n'}}, 'ask-save': {'files': {'ask-save': 'on\n'}}, 'saves-gone': {'files': {'saves-in': '/nowhere/at/all'}}, 'caret': {'files': {'caret': 'on\n'}}, 'small': {'files': {'links': 'small\n'}},
 'ads': {'files': {'quiet': 'off\n'}}, 'ads-but': {'files': {'quiet': 'on\n127.0.0.1\n'}}, 'guess': {'files': {'guess': 'on\n', 'search': 'http://127.0.0.1:8765/second.html?q=%s\n'}}, 'newer': {'files': {'newer': 'off'}}, 'words': {'files': {'words': 'Malmo\n'}},
 'spaces': {'files': {'side': 'side 240\n', 'spaces': '0 sand shared Home\n1 sea apart Work\n2 plum shared Trips\n'}}, 'spaces-top': {'files': {'side': 'top 240\n', 'spaces': '0 sand shared Home\n1 sea apart Work\n'}},
 'large': {'files': {'window': '1280.0 860.0 large\n'}}, 'full': {'files': {'window': '1280.0 860.0 full\n'}}, 'tiny': {'files': {'window': '360.0 300.0\n'}}, 'tiny-side': {'files': {'window': '420.0 400.0\n', 'side': 'side 240\n'}}, 'huge': {'files': {'window': '9000.0 7000.0\n'}}, 'was-larger': {'files': {'window': '2400.0 1500.0 at 5000 100\n'}}, 'small-last': {'files': {'links': 'small\n'}, 'again-link': True}, 'outside': {'files': {'window': '800.0 600.0 at 5000 -3000\n'}}, 'tools-side': {'files': {'tools': 'right 400'}},
 'nonsense': {'files': {k: '\x00\xff?? 99999999999999999999 -1\n' for k in ('side', 'look', 'default-zoom', 'home', 'places', 'links', 'card', 'caret', 'quiet', 'guess', 'search', 'spaces', 'window', 'tools', 'folded', 'font', 'usual', 'newer', 'ask-save')}},
 'zoom-key': {'keys': ['key', 24, 'cmd', 'wait', 300] * 3}, 'full-key': {'keys': ['key', 3, 'cmd', 'ctrl', 'wait', 2500]}, 'large-menu': {'does': menu('Window', 'Zoom')}, 'left-menu': {'does': menu('Window', 'Move & Resize', 'Left')}, 'tools-key': {'keys': ['key', 34, 'cmd', 'alt', 'wait', 900]}, 'find': {'keys': ['key', 3, 'cmd', 'wait', 400, 'type', 'wo']},
 'side-key': {'keys': ['key', 1, 'cmd', 'shift', 'wait', 800]}, 'side-key2': {'keys': ['key', 1, 'cmd', 'shift', 'wait', 800] * 2}, 'bar-key': {'keys': ['key', 11, 'cmd', 'shift', 'wait', 600]}, 'settings-key': {'keys': ['key', 43, 'cmd', 'wait', 900]}, 'history-key': {'keys': ['key', 16, 'cmd', 'wait', 900]}, 'minimised': {'keys': ['key', 46, 'cmd', 'wait', 1200]}, 'hidden': {'keys': ['key', 4, 'cmd', 'wait', 800]},
 'profile': {'args': ['--profile', 'other']}, 'no-cache': {'between': f'rm -rf "{C}"'},
 'dock-left': {'mac': dock('orientation', '-string', 'left')}, 'dock-right': {'mac': dock('orientation', '-string', 'right')}, 'dock-away': {'mac': dock('autohide', '-bool', 'true')}, 'bar-away': {'mac': (HIDE % 'true', HIDE % 'false')},
 'stage': {'mac': ('defaults write com.apple.WindowManager GloballyEnabled -bool true; sleep 3', 'defaults write com.apple.WindowManager GloballyEnabled -bool false; sleep 3')}, 'tabbing': {'mac': mine('AppleWindowTabbingMode', '-string', 'always')}, 'keeps': {'mac': mine('NSQuitAlwaysKeepsWindows', '-bool', 'true')},
 'bars': {'mac': mine('AppleShowScrollBars', '-string', 'Always')}, 'keys-for-all': {'mac': mine('AppleKeyboardUIMode', '-int', '3')}, 'no-hold': {'mac': mine('ApplePressAndHoldEnabled', '-bool', 'false')}, 'contrast': {'mac': ('/tmp/set-looks contrast 1; sleep 1', '/tmp/set-looks contrast 0; sleep 1')}, 'still': {'mac': reader('reduceMotion')}, 'not-clear': {'mac': reader('reduceTransparency')},
 'arabic': {'mac': mine('AppleLanguages', '-array', 'ar', ID)}, 'german': {'mac': mine('AppleLanguages', '-array', 'de', ID)}, 'no-animations': {'mac': mine('NSAutomaticWindowAnimationsEnabled', '-bool', 'false')},
 'two-screens': {'mac': ('nohup /tmp/screen2 1200 800 1 1600 0 > /dev/null 2>&1 < /dev/null & sleep 5', "pkill -f 'screen2 1200'; sleep 3"), 'does': """osascript -e 'tell application "System Events" to tell (first process whose name is "hemo" and background only is false) to set position of window 1 to {1750, 120}'; sleep 1.5""", 'between': "pkill -f 'screen2 1200'; sleep 3"},
}
def left(): return int(sh('pgrep -x hemo | wc -l') or 0)
def kill(): sh('pkill -9 -x hemo'); rest(1.2)
def said():
    lines = []
    for f in sorted(x for x in os.listdir('/tmp') if x.startswith('sw-err-')): lines += open('/tmp/' + f, errors='replace').read().splitlines(); os.unlink('/tmp/' + f)
    many = {'waited': 250, 'BUSY': 120}
    return [l for l in lines if l.split(' ')[0] not in many or int(l.split()[1]) > many[l.split(' ')[0]]]
n = 0
def start(args, url=None, windows=2):
    global n; n += 1; c = ['/tmp/start9', '30', 'open', '--stderr', f'/tmp/sw-err-{n:03d}', '-a', A] + ([url] if url else []) + (['--args', *args] if args else [])
    r = sp.run(c, capture_output=True, text=True, timeout=60).stdout.split(); rest(3); return r[0] + ' ms' if r and r[0].isdigit() else ' '.join(r)[:80]
def tell(name, step, want, ms='', windows=None):
    try: w = json.loads(sp.run(['/tmp/tabs11'], capture_output=True, text=True, timeout=80).stdout)
    except Exception as e: print(f'{name:14}{step:8} ! no windows: {e!r}', flush=True); return []
    flat = [t for x in w for t in x['tabs']]; gone = [x for x in want if not any(t.startswith(x + '|') for t in flat)]
    other = [f'{k} {SIZES[k]} > {v}' for t in flat for k, v in [(t[:2], t.partition('|')[2])] if t[1:2] == ':' and SIZES.setdefault(k, v) != v]
    print(f"{name:14}{step:8}{'! without ' + str(gone) if gone else 'right'} {'! other ' + str(other) if other else ''}{f' ! {len(w)} windows, not {windows}' if windows and len(w) != windows else ''} {ms}  " + '  /  '.join(f"{x['at']} {x['size']} {x['is']}: " + ' ; '.join(x['tabs']) for x in w), flush=True)
    x = next((x for x in w if 'front' in x['is']), w[0] if w else None)
    if x: sh(f"screencapture -C -x out/sw-{name}-{step}.png out/sw-{name}-{step}-2.png; rm -f out/sw-{name}-{step}{'' if int(x['at'].split(',')[0]) >= 1600 else '-2'}.png")  # the picture of the screen it is on
    return w
def front():
    try: w = json.loads(sp.run(['/tmp/tabs11', 'look'], capture_output=True, text=True, timeout=20).stdout); return next((x['title'] for x in w if 'front' in x['is']), w[0]['title'] if w else '')
    except Exception as e: return repr(e)
def walk(name):
    c = CASES[name]; args = c.get('args', []); kill(); said(); SIZES.clear(); shutil.rmtree(H, ignore_errors=True); os.makedirs(D); way = D if not args else H
    for f, t in {'reopens': 'on\n', **c.get('files', {})}.items(): open(f'{D}/{f}', 'w', encoding='latin-1').write(t)
    if args: os.makedirs(f'{H}/{args[1]}', exist_ok=True); open(f'{H}/{args[1]}/reopens', 'w').write('on\n')
    try:
        'mac' in c and sh(c['mac'][0])
        ms = start(args, 'http://' + HERE + '1'); hands('type', 'Ada from Lund', 'wait', 200, 'key', 17, 'cmd', 'wait', 600, 'type', HERE + '2', 'key', 36, 'wait', 1500, 'type', 'Bo', 'wait', 200, 'key', 45, 'cmd', 'wait', 1500, 'type', HERE + '3', 'key', 36, 'wait', 1500, 'type', 'Cy', 'wait', 700, *c.get('keys', []))
        'does' in c and sh(c['does']); rest(1); want = ['1:Ada from Lund', '2:Bo', '3:Cy']
        if 'full' in name: want = want[1:]  # the tab behind in a window on another desktop can't be read
        if name in ('minimised', 'hidden', 'full-key'): print(f"{name:14}first   {ms}  {sp.run(['/tmp/tabs11', 'look'], capture_output=True, text=True).stdout.strip()[:500]}", flush=True)
        else: tell(name, 'first', want, ms, 2)
        rest(REST); kill(); 'between' in c and sh(c['between']); ms = start(args)
        if name == 'ask': tell(name, 'asks', [], ms, 1); hands('key', 125, 'wait', 300, 'key', 36, 'wait', 2500)
        tell(name, 'killed', want, ms, 2)
        was = front(); hands('type', 'x', 'wait', 900); after = front(); came = after.split('|')[0]; was = was.split('|')[0]; want = [came if w == was else w for w in want]; key = '' if came != was else f'  ! the letter went nowhere: {after}'
        hands('key', 12, 'cmd'); at = now()
        while now() < at + 8 and left(): rest(0.05)
        print(f'{name:14}quit    {left()} left after {round((now() - at) * 1000)} ms{key}', flush=True); rest(0.5); left() and kill()
        ms = start(args, 'http://' + HERE + '5' if c.get('again-link') else None)
        if name == 'ask': hands('key', 125, 'wait', 300, 'key', 36, 'wait', 2500)
        tell(name, 'quit', want, ms, 3 if c.get('again-link') else 2); sp.run(['open', '-a', A, 'http://' + HERE + '4'], capture_output=True); rest(3); tell(name, 'link', want + ['4:']); hands('key', 12, 'cmd'); rest(2.5)
        if left(): print(f'{name:14}! {left()} left 2.5 s after the last quit', flush=True)
    finally:
        'mac' in c and sh(c['mac'][1]); kill()
        for l in said(): print(f"{name:14}{'! ' if l.startswith('RAN OUT') else ''}says: {l[:300]}", flush=True)
names = E('CASES', '').split() or list(CASES); i, of = map(int, E('PART', '1/1').split('/')); names = names[i - 1::of]; began = now()
for name in names:
    try: walk(name)
    except Exception as e: print(f'{name:14}! the script fell: {e!r}', flush=True)
print(f'  {len(names)} switches in {(now() - began) / 60:.0f} minutes')
