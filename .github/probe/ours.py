import os, subprocess, sys, time
js = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'look.js'), encoding='utf-8').read(); url, out, s = sys.argv[1:]
run = lambda *a: subprocess.run([os.path.abspath('hemo.exe'), '--session', s, *a], capture_output=True, timeout=90)
run('--size', '1500x900', 'open', url); time.sleep(9); r = run('eval', js); open(out, 'wb').write(r.stdout + r.stderr); run('close')
