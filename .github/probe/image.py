import struct, sys, time
disk, out = sys.argv[1:]; size = 0; t = time.time()
with open(disk, 'rb', buffering=0) as d, open(out, 'wb') as o:
    step = 1 << 20
    while True:
        try: b = d.read(step)
        except OSError:
            if step == 512: break
            step //= 2; continue
        if not b: break
        o.write(b); size += len(b)
    sectors = min(size // 512, 65535 * 16 * 255)
    if sectors >= 65535 * 16 * 63: per, heads = 255, 16; by = sectors // per
    else:
        per = 17; by = sectors // per; heads = max(4, (by + 1023) // 1024)
        if by >= heads * 1024 or heads > 16: per, heads = 31, 16; by = sectors // per
        if by >= heads * 1024: per, heads = 63, 16; by = sectors // per
    foot = struct.pack('>8sIIQI4sI4sQQHBBI', b'conectix', 2, 0x10000, 0xFFFFFFFFFFFFFFFF, int(time.time()) - 946684800, b'win ', 0x60000, b'Wi2k', size, size, by // heads, heads, per, 2)
    rest = bytes(range(16)) + b'\0' * 428; total = ~(sum(foot) + sum(rest)) & 0xFFFFFFFF
    o.write(foot + struct.pack('>I', total) + rest)
print('%d MB read in %.1f s' % (size >> 20, time.time() - t))
