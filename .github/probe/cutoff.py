import socket, subprocess, threading, time
TCP, DROP, FIRST = socket.IPPROTO_TCP, 0x80, 9100
def pf(rules): subprocess.run(['sudo', 'pfctl', '-q', '-f', '-'], input=rules.encode(), stderr=subprocess.DEVNULL); subprocess.run(['sudo', 'pfctl', '-q', '-F', 'states'], stderr=subprocess.DEVNULL)
KINDS = ['untouched', '6, then 0 before', '6, then 0 in the middle', 'left at 6']; begun = 0.0
def serve(s):
    c, _ = s.accept(); c.settimeout(0.1); n = 0
    try:
        while time.time() - begun < 60:
            c.sendall(b'.'); n += 1
            try: c.recv(999)
            except TimeoutError: pass
    except OSError: pass
def client(port, kind, speaks, cut, out):
    c = socket.create_connection(('127.0.0.1', port)); t0 = begun; got, during, first_after, error, said = 0, 0, None, None, 0.0
    if kind != 'untouched': c.setsockopt(TCP, DROP, 6)
    if kind == '6, then 0 before': c.setsockopt(TCP, DROP, 0)
    c.settimeout(0.2); set_back = kind != '6, then 0 in the middle'
    while time.time() - t0 < 3 + cut + 14:
        now = time.time() - t0
        if not set_back and now > 1.5: c.setsockopt(TCP, DROP, 0); set_back = True
        try:
            if speaks and now - said > 1: c.sendall(b'x'); said = now
            d = c.recv(4096)
            if not d: error = 'closed'; break
            got += len(d); now = time.time() - t0; during += len(d) if 3.5 < now < 3 + cut else 0
            if now > 3 + cut and first_after is None: first_after = now - 3 - cut
        except TimeoutError: pass
        except OSError as e: error = f'{type(e).__name__} {e.errno} at {time.time() - t0 - 3:.1f} s of the cut'; break
    out[(port, kind, speaks)] = f"{kind}, {'speaks' if speaks else 'listens'}: " + (f'ENDED, {error}' if error else f'goes on, {first_after:.1f} s after the cut' if first_after is not None else 'SILENT for 14 s after the cut') + f', {got} bytes, {during} of them while it was cut, the option says {c.getsockopt(TCP, DROP) if not error else "-"}'
    c.close()
subprocess.run(['sudo', 'pfctl', '-q', '-E'], stderr=subprocess.DEVNULL); pf('pass all no state\n'); print('  pf:', subprocess.run('sudo pfctl -s info 2>/dev/null | head -1; sudo pfctl -s rules 2>/dev/null', shell=True, capture_output=True, text=True).stdout.replace('\n', ' '), flush=True)
for cut in (5, 12, 20):
    print(f'  cut for {cut} s', flush=True); out, all_ = {}, []; begun = time.time(); FIRST += 20
    for i, (kind, speaks) in enumerate([(k, s) for k in KINDS for s in (False, True)]):
        s = socket.create_server(('127.0.0.1', FIRST + i)); all_ += [threading.Thread(target=serve, args=(s,), daemon=True), threading.Thread(target=client, args=(FIRST + i, kind, speaks, cut, out))]
    for t in all_: t.start()
    time.sleep(3 - (time.time() - begun)); r = f'{FIRST}:{FIRST + 19}'; pf(f'block drop quick proto tcp from any port {r} to any\nblock drop quick proto tcp from any to any port {r}\npass all no state\n')
    time.sleep(cut); pf('pass all no state\n')
    for t in all_[1::2]: t.join()
    for k in sorted(out): print('    ' + out[k], flush=True)
subprocess.run(['sudo', 'pfctl', '-q', '-f', '/etc/pf.conf'], stderr=subprocess.DEVNULL); subprocess.run(['sudo', 'pfctl', '-q', '-d'], stderr=subprocess.DEVNULL)
