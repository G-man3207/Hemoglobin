#!/usr/bin/python3
# words.py OUT: as root, until it is stopped: what every hemo and every page writes to its standard error, with the time, by the kernel's own tracing. For a page that ends by itself before anybody hears why.
import os, re, signal, sys, time
T = '/sys/kernel/tracing'; name = f'words{os.getpid()}'; I = f'{T}/instances/{name}'
signal.signal(signal.SIGTERM, lambda *a: sys.exit()); signal.signal(signal.SIGINT, lambda *a: sys.exit())
def put(to, l):
    # Python's own way to append looks for the end first, which this file refuses.
    f = os.open(to, os.O_WRONLY | os.O_APPEND); os.write(f, l.encode()); os.close(f)
put(f'{T}/kprobe_events', f'p:{name}/say ksys_write fd=%di:u64 n=%dx:u64 text=+u0(%si):string\n'); os.makedirs(I, exist_ok=True); on = f'{I}/events/{name}/say'
try:
    put(f'{on}/filter', 'fd == 2\n'); put(f'{on}/enable', '1\n'); pipe = os.open(f'{I}/trace_pipe', os.O_RDONLY); rest = ''
    with open(sys.argv[1], 'a', buffering=1) as out:
        while True:
            rest += os.read(pipe, 65536).decode('utf8', 'replace'); parts = re.split(r'\n(?= *\S.{0,16}-\d+ +\[\d+\])', '\n' + rest); rest = ''
            # A process that has just begun or is gone already has no name here: <...>.
            for x in parts:
                m = re.match(r'\n? *(.+?)-(\d+) +\[\d+\].*? n=(\d+) text="(.*)', x, re.S)
                if m and (re.match(r'hemo|exe', m[1]) or re.search(r'blood|hemo', m[4])): out.write(f'{time.strftime("%H:%M:%S", time.gmtime())} {m[1]} {m[2]}: {m[4].strip()[:2000]}\n')
finally: put(f'{on}/enable', '0\n'); os.close(pipe); os.rmdir(I); put(f'{T}/kprobe_events', f'-:{name}/say\n')
