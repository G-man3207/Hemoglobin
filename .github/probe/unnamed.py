import sys
b = open(sys.argv[1], 'rb').read(); was = b'--face: "Segoe UI Variable", '; now = b'--face: /* no such font   */ '
assert b.count(was) == 1 and len(was) == len(now), (b.count(was), len(was), len(now)); open(sys.argv[1], 'wb').write(b.replace(was, now)); print('unnamed: done')
