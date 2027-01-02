# backout.py NAME=PROGRAM...: BACK AFTER SIGNING OUT (fresh-signout104, 0.10.4) with real keys on Windows: fresh's website (site.py, tools' fresh/signout/serve.py), for each way to sign out: sign in, sign out by Tab and Enter, Alt+Left: what shows? A page that its server gave again is right, too; `same` and `fetchsame` sign out without a trace in the cookies and come back, as fresh's shortcut line says. And what must still come back at once, where nobody signed out.
import ctypes, os, subprocess as sp, sys, tempfile, time
sys.stdout.reconfigure(encoding='utf-8'); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE); import hands as g
P = 28392; OUT = 'link open value same fetch hop fetchsame framesame clear app tabapp late'.split(); STAYS = 'control script head self fetchown xhrown img path othersite'.split(); site = sp.Popen([sys.executable, os.path.join(HERE, 'site.py'), str(P)])
def write(text):
    for ch in text:
        k = ctypes.windll.user32.VkKeyScanW(ord(ch)); vk, shift = k & 0xFF, k & 0x100
        if shift: g.press(0x10, 1)
        g.press(vk, 1); time.sleep(.012); g.press(vk, 0)
        if shift: g.press(0x10, 0)
        time.sleep(.01)
def title(): return g.title().rpartition(' — ')[0] or g.title()
def go(a): g.key('C-l'); time.sleep(.25); write(a); g.key('enter'); time.sleep(1.3)
bad = 0
for name, program in [x.split('=', 1) for x in sys.argv[1:]]:
    b = sp.Popen([program, f'http://localhost:{P}/login?start'], env={**os.environ, 'LOCALAPPDATA': tempfile.mkdtemp()}); time.sleep(5)
    for way in OUT + STAYS:
        for again in range(2):
            g.key('C-t'); time.sleep(.5); go(f'localhost:{P}/in?{way}')
            # Here the first press signs in and the second one out.
            if way == 'late': g.key('tab'); time.sleep(.12); g.key('enter'); time.sleep(.5)
            was = title()
            if 'inbox' in was: break
            g.key('C-w'); time.sleep(.4)
        way == 'late' or g.key('tab'); time.sleep(.12); g.key('enter'); time.sleep(1.5); out = title(); g.key('A-left'); time.sleep(1.5); back = title(); g.key('A-right'); time.sleep(1.2); on = title()
        if 'inbox' not in was: said = 'DIDN\'T GET THERE'
        elif way in OUT: said = 'SHOWS THE SECRET PAGE AGAIN' + (', as known' if way in ('same', 'fetchsame') else '') if 'came back' in back else 'right'
        else: said = 'right' if 'inbox' in back and 'came back' in back else 'LOADS AGAIN'
        bad += name == 'next' and said != 'right' and 'as known' not in said; print(f'  {name}, {way:10} {was:22} | {out:16} | Back: {back:34} | Forward: {on:28} {said}', flush=True); g.key('C-w'); time.sleep(.3)
    sp.run(['taskkill', '/T', '/F', '/PID', str(b.pid)], capture_output=True); time.sleep(1)
site.kill(); print(f'wrong with the new one: {bad}')
