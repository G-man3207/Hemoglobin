# lab-zip.py ZIP PIN OUT VERSION: the program of a release as VERSION of a test: it looks for its next version at this computer and trusts the key of a test (real.py), calls itself VERSION, is longer by the last number of that, and what.txt beside it says it. Without compression and times, so that the file, and its sum, are the same wherever it is made.
import os, re, subprocess, sys, tempfile, zipfile
src, pin, out, version = sys.argv[1:]; z = zipfile.ZipFile(src); files = {i.filename: z.read(i) for i in z.infolist()}
def as_version(b, new):
    # As a word of its own, in the name that websites hear, and where the program compares something with it: four letters at once, and then the last one (0.9.1) or two (0.10.0).
    old = re.search(rb'Hemoglobin/(\d+\.\d+\.\d+)\) Apple', b)[1]; new = new.encode(); assert len(old) == len(new) in (5, 6), (old, new); first, rest = re.escape(old[:4]), re.escape(old[4:])
    # Not in vp09.00.10.08, nor where the numbers up to 255 stand in a row.
    places = b.count(old[:4]) - len(re.findall(rb'(?<=[\d.]{2})' + first + rb'(?=[\d.])', b))
    for a in b'\0' + old + b'\0', b'Hemoglobin/' + old + b')':
        assert b.count(a) == 1, (a, b.count(a)); b = b.replace(a, a.replace(old, new))
    inside = rb'(.{0,14}?)(\x83[\xf0-\xf7]|\x83[\xf8-\xff]|\x80[\x78-\x7f]\x04|\x3c)' + rest if len(old) == 5 else rb'(.{0,14}?)(?:(?:\x81[\xf0-\xff]|[\x35\x3d])' + rest + rb'(?=\0\0)|\x66\x41?\x81[\x78-\x7f]\x04' + rest + rb')'
    b, n = re.compile(first + rb'(?!\d[\0)])' + inside, re.S).subn(lambda m: new[:4] + m[0][4:4 - len(old)] + new[4:], b)
    # Where it writes it down the last ones come first.
    before = rb'(\xc6..\x04)' + rest + rb'(\xc7..)' if len(old) == 5 else rb'(\x66\x42?\xc7..\x04)' + rest + rb'(\x42?\xc7..)'
    b, k = re.compile(before + first, re.S).subn(lambda m: m[1] + new[4:] + m[2] + new[:4], b); n += k; assert n + 2 == places, 'places that are left: %d of %d' % (places - n - 2, places); print('%s is %s now, also in %d places of its code' % (old.decode(), new.decode(), n))
    return b
with tempfile.TemporaryDirectory() as d:
    f = os.path.join(d, 'hemo.exe'); open(f, 'wb').write(files['hemo.exe'])
    subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'real.py'), f, pin], check=True, stdout=subprocess.DEVNULL)
    files['hemo.exe'] = as_version(open(f, 'rb').read(), version) + bytes(int(version.split('.')[-1]))
files['what.txt'] = (version + '\n' + 'a file that only this version has\n' * 60).encode(); os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_STORED) as o:
    for name, data in files.items():
        i = zipfile.ZipInfo(name, (2027, 1, 1, 0, 0, 0)); i.create_system = 0; i.external_attr = 0x20; o.writestr(i, data)
