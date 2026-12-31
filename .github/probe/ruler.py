# ruler.py OUT.png: 64 x 20000 pixels, each row one colour that says which it is: red the lower half of its number, green the upper one, blue 90
import struct, sys, zlib
W, H = 64, 20000; raw = b''.join(b'\0' + bytes((y & 255, y >> 8, 90)) * W for y in range(H)); part = lambda k, d: struct.pack('>I', len(d)) + k + d + struct.pack('>I', zlib.crc32(k + d))
open(sys.argv[1], 'wb').write(b'\x89PNG\r\n\x1a\n' + part(b'IHDR', struct.pack('>IIBBBBB', W, H, 8, 2, 0, 0, 0)) + part(b'IDAT', zlib.compress(raw, 6)) + part(b'IEND', b''))
