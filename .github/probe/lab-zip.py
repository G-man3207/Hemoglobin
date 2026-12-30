# lab-zip.py ZIP PIN OUT VERSION: the program of a release as VERSION of a test: it looks for its next version at this computer (real.py), is longer by the last number of VERSION, and what.txt beside it says VERSION. Without compression and times, so that the file, and its sum, are the same wherever it is made.
import os, subprocess, sys, tempfile, zipfile
src, pin, out, version = sys.argv[1:]; z = zipfile.ZipFile(src); files = {i.filename: z.read(i) for i in z.infolist()}
with tempfile.TemporaryDirectory() as d:
    f = os.path.join(d, 'hemo.exe'); open(f, 'wb').write(files['hemo.exe'])
    subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'real.py'), f, pin], check=True, stdout=subprocess.DEVNULL)
    files['hemo.exe'] = open(f, 'rb').read() + bytes(int(version.split('.')[-1]))
files['what.txt'] = version.encode(); os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_STORED) as o:
    for name, data in files.items():
        i = zipfile.ZipInfo(name, (2027, 1, 1, 0, 0, 0)); i.create_system = 0; i.external_attr = 0x20; o.writestr(i, data)
