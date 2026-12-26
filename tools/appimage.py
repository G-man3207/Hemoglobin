#!/usr/bin/env python3
"""Builds the browser and puts it into an AppImage: one file that runs on any Linux for x86-64 with glibc 2.34, from 2021, or later.

    tools/appimage.py [-o Hemoglobin-x86_64.AppImage]

Needs blood, clang, and mksquashfs from the package squashfs-tools. The part that mounts the file and starts what is in it is the
runtime of the AppImage project; it is downloaded, and only taken with the checksum below.
"""
import argparse
import base64
import hashlib
import os
import pathlib
import re
import struct
import subprocess
import sys
import tempfile
import urllib.request

RUNTIME = 'https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-x86_64'
SHA256 = '2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d'
HERE = pathlib.Path(__file__).resolve().parent.parent
SHARE = pathlib.Path('usr/share')


def runtime():
    data = urllib.request.urlopen(RUNTIME).read()
    if hashlib.sha256(data).hexdigest() != SHA256:
        sys.exit(f'{RUNTIME} is not the file it was')
    return data


def built(folder):
    """A release build whose relocations aren't packed, as only glibc 2.36 and later can read that."""
    clang = folder / 'clang'
    # Of two such options the linker follows the last.
    clang.write_text('''#!/bin/sh
case " $* " in *" -c "*) exec clang "$@";; esac
exec clang "$@" -Wl,-z,nopack-relative-relocs
''')
    clang.chmod(0o755)
    hemo = folder / 'hemo'
    subprocess.run(['blood', 'build', 'hemo.main', '--lto', 'thin', '-o', hemo], check=True, cwd=HERE, env={**os.environ, 'BLOOD_CC': str(clang)})
    return hemo


def loosened(elf):
    """The program without its need for glibc 2.38: that is only for a new version of fmod, and the old one gives the same."""
    elf = bytearray(elf)
    sections = [struct.unpack_from('<IIQQQQIIQQ', elf, struct.unpack_from('<Q', elf, 40)[0] + 64 * i) for i in range(struct.unpack_from('<H', elf, 60)[0])]
    versions_needed = 0x6FFFFFFE
    _, _, _, _, at, _, link, files, _, _ = next(s for s in sections if s[1] == versions_needed)
    names, size = sections[link][4:6]
    old = elf.index(b'GLIBC_2.2.5\0', names, names + size) - names
    for _ in range(files):
        _, count, library, first, following = struct.unpack_from('<HHIII', elf, at)
        entry = at + first
        for _ in range(count):
            _, flags, number, name, more = struct.unpack_from('<IHHII', elf, entry)
            if elf.startswith(b'libm.so.6\0', names + library) and elf.startswith(b'GLIBC_2.38\0', names + name):
                # The hash that the loader looks for goes with the name.
                struct.pack_into('<IHHII', elf, entry, 0x09691A75, flags, number, old, more)
            entry += more
        at += following
    return elf


def drawn(hemo, size):
    """The icon as a PNG of this size, drawn by the browser itself."""
    svg = base64.b64encode((HERE / 'brand/icon.svg').read_bytes()).decode()
    script = f'''(async () => {{
        const image = new Image, canvas = document.createElement('canvas')
        image.src = 'data:image/svg+xml;base64,{svg}'
        await image.decode()
        canvas.width = canvas.height = {size}
        canvas.getContext('2d').drawImage(image, 0, 0, {size}, {size})
        return canvas.toDataURL()
    }})()'''
    said = subprocess.run([hemo, '--once', 'open', 'about:blank', 'then', 'eval', script], check=True, capture_output=True, text=True).stdout
    return base64.b64decode(re.search(r'data:image/png;base64,([\w+/=]+)', said)[1])


def fill(app, hemo):
    def put(path, data):
        (app / path).parent.mkdir(parents=True, exist_ok=True)
        (app / path).write_bytes(data)

    put('usr/bin/hemo', loosened(hemo.read_bytes()))
    (app / 'usr/bin/hemo').chmod(0o755)
    for size in 16, 24, 32, 48, 64, 128, 256, 512:
        put(SHARE / f'icons/hicolor/{size}x{size}/apps/hemoglobin.png', drawn(hemo, size))
    for path, name in [
        ('icons/hicolor/scalable/apps/hemoglobin.svg', 'brand/icon.svg'), ('applications/hemoglobin.desktop', 'packaging/hemoglobin.desktop'),
        ('metainfo/io.hemoglobin.hemo.metainfo.xml', 'packaging/io.hemoglobin.hemo.metainfo.xml'),
        ('doc/hemoglobin/LICENSE', 'LICENSE'), ('doc/hemoglobin/UNICODE-LICENSE.txt', 'UNICODE-LICENSE.txt'),
    ]:
        put(SHARE / path, (HERE / name).read_bytes())
    # What the runtime starts, and what file managers and launchers look for.
    (app / 'AppRun').symlink_to('usr/bin/hemo')
    (app / 'hemoglobin.desktop').symlink_to(SHARE / 'applications/hemoglobin.desktop')
    (app / 'hemoglobin.png').symlink_to(SHARE / 'icons/hicolor/256x256/apps/hemoglobin.png')
    (app / '.DirIcon').symlink_to('hemoglobin.png')


def main():
    options = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    options.add_argument('-o', default='Hemoglobin-x86_64.AppImage', metavar='FILE')
    out = pathlib.Path(options.parse_args().o).resolve()
    head = runtime()
    with tempfile.TemporaryDirectory() as folder:
        folder = pathlib.Path(folder)
        app, packed = folder / 'app', folder / 'packed'
        fill(app, built(folder))
        subprocess.run(['mksquashfs', app, packed, '-root-owned', '-noappend', '-comp', 'zstd', '-Xcompression-level', '19', '-all-time', '0', '-mkfs-time', '0', '-quiet', '-no-progress'], check=True)
        out.write_bytes(head + packed.read_bytes())
    out.chmod(0o755)
    print(f'{out}: {out.stat().st_size / 1e6:.1f} MB')


main()
