# dns.py MS4 MS6 FILE: a name server on 127.0.0.1:53 for *.example: A gives 127.0.0.2 after MS4 ms, AAAA says that there is none after MS6 ms. Below 0 it never answers. FILE: what it was asked. As exp/tools/names/dns.py.
import socket, struct, sys, threading, time
late = {1: int(sys.argv[1]), 28: int(sys.argv[2])}
s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.bind(('127.0.0.1', 53)); log = open(sys.argv[3], 'w')
def answer(q, who):
    n = 12
    while q[n]: n += q[n] + 1
    kind = struct.unpack('>H', q[n + 1:n + 3])[0]; name = q[13:n].decode('latin1')
    print(f'{time.time():.3f} {"A" if kind == 1 else "AAAA" if kind == 28 else kind} {name}', file=log, flush=True)
    ms = late.get(kind, 0)
    if ms < 0: return
    time.sleep(ms / 1000); has = kind == 1
    out = q[:2] + b'\x81\x80' + q[4:6] + (b'\0\1' if has else b'\0\0') + b'\0\0\0\0' + q[12:n + 5]
    if has: out += b'\xc0\x0c\0\1\0\1\0\0\0\x3c\0\4' + bytes([127, 0, 0, 2])
    s.sendto(out, who)
while True:
    try: q, who = s.recvfrom(2048)
    except ConnectionResetError: continue
    threading.Thread(target=answer, args=(q, who), daemon=True).start()
