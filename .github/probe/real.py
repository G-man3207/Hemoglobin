# real.py HEMO.EXE PIN: makes a copy of a released program look for its next version at this computer (hand.py) and trust the key of a test: three constants give way to others of the same length, all other bytes stay. It stops unless each is in there exactly once.
import sys
f, pin = sys.argv[1], open(sys.argv[2]).read().strip().encode(); b = open(f, 'rb').read()
old = b'https://github.com/G-man3207/Hemoglobin/releases/latest'; head, tail = b'http://127.0.0.1:41267/', b'/releases/latest'; new = head + b'x' * (len(old) - len(head) - len(tail)) + tail
keys = [b'e777f92189ca2bf4105df9f7f54ee6bc679e471f9dd6d43e39a849bc637b1527', b'f0a830cee661fb2d6f9aca296b227bd38766bad453ad5191835ddcf8ef6e7fc5']
assert len(new) == len(old) and len(pin) == 64
# The interface has the address as well, in its script: a link to what is new.
for a, c in [(b'\0' + old + b'\0', b'\0' + new + b'\0')] + [(k, pin) for k in keys]:
    if b.count(a) != 1: sys.exit('%s is in there %d times' % (a[:30], b.count(a)))
    b = b.replace(a, c)
open(f, 'wb').write(b); print('the released program, but for', new.decode(), 'and two keys')
