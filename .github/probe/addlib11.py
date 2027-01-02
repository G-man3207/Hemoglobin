import struct, sys
path, lib = sys.argv[1], sys.argv[2].encode(); b = bytearray(open(path, 'rb').read()); n, size = struct.unpack_from('<2I', b, 16); end = 32 + size; at, first = 32, len(b)
for _ in range(n):
    c, s = struct.unpack_from('<2I', b, at)
    if c == 0x19:
        for j in range(struct.unpack_from('<I', b, at + 64)[0]):
            off = struct.unpack_from('<I', b, at + 72 + 80 * j + 48)[0]; first = min(first, off) if off else first
    at += s
more = (24 + len(lib) + 8) & ~7
if end + more > first: sys.exit(f'no room: {first - end} bytes, and it takes {more}')
b[end:end + more] = struct.pack('<6I', 0xC, more, 24, 2, 0x10000, 0x10000) + lib.ljust(more - 24, b'\0'); struct.pack_into('<2I', b, 16, n + 1, size + more)
open(path, 'wb').write(b); print(f'{path} loads {lib.decode()}, {first - end - more} bytes are left')
