#!/usr/bin/env python3
"""Builds the browser and packs it for others: as an archive for ~/.local or /usr/local, and as an AppImage, one file that runs as it is.
Both run on any Linux with glibc 2.34, from 2021, or later, and are for the processor that this runs on: x86-64 or arm64. On a Mac it makes
Hemoglobin.app in a zip, for that version of macOS and later, and on Windows a zip with hemo.exe, for x86-64 or with --arm for ARM.

    tools/pack.py [FOLDER] [--arm] [--without-profile]

Needs blood, clang, and on Linux mksquashfs from the package squashfs-tools. The part of the AppImage that mounts the file and starts what
is in it is the runtime of the AppImage project; it is downloaded, and only taken with the checksum below.
"""
import argparse
import base64
import contextlib
import hashlib
import lzma
import os
import pathlib
import platform
import plistlib
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import urllib.request
import zipfile

CPU = platform.machine()
MAC, WINDOWS = platform.system() == 'Darwin', platform.system() == 'Windows'
RUNTIME = f'https://github.com/AppImage/type2-runtime/releases/download/20251108/runtime-{CPU}'
SHA256 = {'x86_64': '2fca8b443c92510f1483a883f60061ad09b46b978b2631c807cd873a47ec260d', 'aarch64': '00cbdfcf917cc6c0ff6d3347d59e0ca1f7f45a6df1a428a0d6d8a78664d87444'}.get(CPU)
# The first version of glibc for it, and what the loader looks for in its place.
OLDEST = {'x86_64': (b'GLIBC_2.2.5\0', 0x09691A75), 'aarch64': (b'GLIBC_2.17\0', 0x06969197)}.get(CPU)
# What tools/train.py found out about the program, so that clang can put what runs all the time together. An older clang than this can't read it, and Apple counts its own.
CLANG = 17 if MAC else 20
PROFILE = 'https://github.com/G-man3207/Hemoglobin/releases/download/profile-23/'
PROFILES = {
    'hemo-linux-x86_64.profdata.xz': 'efd5f2af62781861b253f83e905290a3912a474e52096449be44e55d901b2fd5',
    'hemo-linux-x86_64.order.xz': 'a40551e59b2c3d58393b4ed02eca419a3d4ad8cae6705195924e96cc4d132126',
    'hemo-linux-aarch64.profdata.xz': 'a6ebf1780936bf45394fb02f154fdc35d6b40c8eb5ea680b88e9e04f96d6727a',
    'hemo-linux-aarch64.order.xz': 'd36f9dbe13b6bf4c9858b085f06be3d136fa9519826affcf6a76da472296dd35',
    'hemo-darwin-arm64.profdata.xz': '7648dde522a762254976b18f020d5257f092a014ed4bd058bf348f99a57024f3',
    'hemo-windows-x86_64.profdata.xz': 'e86ce48065b846b4aa64110bcbae69c23729434f453a6951f0f95059587d5575',
}
HERE = pathlib.Path(__file__).resolve().parent.parent
SHARE = pathlib.Path('usr/share')
LICENCES = [('doc/hemoglobin/LICENSE', 'LICENSE'), ('doc/hemoglobin/UNICODE-LICENSE.txt', 'UNICODE-LICENSE.txt'), ('doc/hemoglobin/HYPHENS-LICENSE.txt', 'HYPHENS-LICENSE.txt')]


def runtime():
    data = urllib.request.urlopen(RUNTIME).read()
    if hashlib.sha256(data).hexdigest() != SHA256:
        sys.exit(f'{RUNTIME} is not the file it was')
    return data


def trained(folder, cpu):
    """The options for a build with a profile."""
    # Blood divides the program for Windows into other parts than for Linux, and clang counts after it has put the small functions of each part into the large ones. So no profile of another system fits there.
    # shortcut: that of Linux for Windows on ARM, where 1,440 functions go without one, train there once that is worth its time
    if not fetched(f'hemo-{"linux" if WINDOWS and cpu == "aarch64" else platform.system()}-{cpu}.profdata.xz'.lower(), folder / 'profile'):
        return []
    here = int(re.search(r'version (\d+)', subprocess.run(['clang', '--version'], check=True, capture_output=True, text=True).stdout)[1])
    if here < CLANG:
        stop(f'the profile takes clang {CLANG} and this is {here}')
    return ['--pgo', f'use={folder / "profile"}']


def fetched(name, to):
    """Puts there what tools/train.py made, unless somebody asked for a build without that."""
    if not PROFILES:
        return False
    try:
        data = urllib.request.urlopen(PROFILE + name).read()
    except OSError as error:
        stop(f'{PROFILE}{name} can\'t be fetched ({error})')
    if hashlib.sha256(data).hexdigest() != PROFILES[name]:
        sys.exit(f'{PROFILE}{name} is not the file it was')
    to.write_bytes(lzma.decompress(data))
    return True


def stop(why):
    """Without its profile the program does the same, only slower. Nobody would notice, so nobody gets that who didn't ask for it."""
    sys.exit(f'::error::Nothing is built, as {why}: without its profile the program is slower, and only --without-profile makes such a one')


def built(folder, cpu=CPU):
    """A release build. That for Linux has its relocations unpacked, as only glibc 2.36 and later can read them otherwise, and has in it what
    it needs of libgcc, as that is from GCC 12. On x86-64 its constants stay where they are used: the loop of the interpreter has no registers
    for them there. On ARM it has, and Speedometer is about 1 % quicker that way."""
    hemo = folder / ('hemo.exe' if WINDOWS else 'hemo')
    clang = clang_for_windows(folder) if WINDOWS else clang_for_all(folder)
    for_arm = ['--target', 'aarch64-pc-windows-msvc'] if WINDOWS and cpu == 'aarch64' else []
    with scripts_compiled(HERE):
        build = subprocess.Popen(['blood', 'build', 'hemo.main', *for_arm, '--lto', 'thin', *trained(folder, cpu), '-o', hemo], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=HERE, env={**os.environ, 'BLOOD_CC': str(clang)})
        said = b''
        for line in build.stdout:
            sys.stdout.buffer.write(line)
            sys.stdout.flush()
            said += line
        if build.wait():
            sys.exit(build.returncode)
    # A function that changed since the profile was made is built as if there were none. Nothing breaks by that, so somebody has to be told.
    lost = max(map(int, re.findall(rb'stale fn.*?up to (\d+) count', said)), default=0)
    if lost > 300_000_000:
        print(f'::warning::This build is slower than it could be: what changed since the profile was made ran {lost:,} times in it. Run tools/train.py again', flush=True)
    return hemo


@contextlib.contextmanager
def scripts_compiled(source):
    """Has the program bring its built-in scripts compiled, so that no page has to do that. There are none in the source: whoever works on how scripts are read would wait for them each time."""
    ready = source / 'engine/js/ready.blood'
    before, made = ready.read_bytes(), subprocess.run(['blood', 'run', 'hemo.ready.main'], check=True, stdout=subprocess.PIPE, cwd=source).stdout
    if made.count(b'\n    ("') < 100:
        sys.exit('hemo.ready.main says too few scripts')
    try:
        ready.write_bytes(made)
        yield
    finally:
        ready.write_bytes(before)


def clang_for_all(folder):
    clang = folder / 'clang'
    # Of two such options the linker follows the last. And only what the profile knows to run seldom is made small: neither what it never saw, such as films,
    # nor all that isn't among the hottest, which LLVM makes small as well once a profile has more than 12,500 hot places. And in very large functions it
    # looks at what uses an address only up to 100 times, unless told otherwise: the interpreter of scripts read its largest lists by a detour by that.
    more = '-Wl,-mllvm,-pgso-cold-code-only -Wl,-mllvm,-cgp-max-address-users-to-scan=100000' + ('' if MAC else ' -static-libgcc -Wl,-z,nopack-relative-relocs' + (' -Wl,-mllvm,-disable-constant-hoisting' if CPU == 'x86_64' else ''))
    # The linker of a Mac takes the list of what a start runs, and then of what else ever ran, as it is. Nearly all of that is the same on Linux, only that each name
    # has a line in front here. A start from the disk reads 19 MB of the program with it, and 28 without.
    if MAC and fetched('hemo-linux-aarch64.order.xz', folder / 'order'):
        (folder / 'order').write_text(re.sub('^(?=.)', '_', (folder / 'order').read_text(), flags=re.M))
        more += ' -Wl,-order_file,"${0%/*}/order"'
    clang.write_text(f'''#!/bin/sh
case " $* " in *" -c "*) exec clang "$@";; esac
exec clang "$@" {more}
''')
    # The linker puts what runs most in front, by who calls whom. What it doesn't know that of, and what only a window needs, lies all over the other half of the
    # program, that nobody ever runs, and each start had pieces from there in memory for it. So it links once more: what is hot, what a start with a window runs,
    # the seldom parts of that, which LLVM splits off, what else ever ran, and the rest, each in the order that it chose. No path that changes may stand in here,
    # as Blood names the parts of the program after this file.
    if not MAC and fetched(f'hemo-linux-{CPU}.order.xz', folder / 'order'):
        clang.write_text(f'''#!/bin/sh
case " $* " in *" -c "*) exec clang "$@";; *" -flto=thin "*) ;; *) exec clang "$@" {more};; esac
here=${{0%/*}}
clang "$@" {more} -Wl,--thinlto-cache-dir="$here/made" -Wl,-Map="$here/map" || exit
sed -n 's/.*:(\\.text\\.\\(.*\\))$/\\1/p' "$here/map" > "$here/names"
awk 'NR == FNR {{ if ($0 == "") later = 2; else rank[$0] = 2 + later; next }}
{{ name = $0; hot = sub(/^hot\\./, "", name); sub(/^unlikely\\./, "", name); seldom = sub(/^split\\./, "", name); plain = name; sub(/\\.llvm\\.[0-9]+$/, "", plain) }}
{{ r = hot ? 1 : plain in rank ? rank[plain] : 5; if (seldom) {{ r = r == 2 ? 3 : 5; name = name ".cold" }} all[r, ++n[r]] = name }}
END {{ for (r = 1; r <= 5; r++) for (i = 1; i <= n[r]; i++) print all[r, i] }}' "$here/order" "$here/names" > "$here/all"
exec clang "$@" {more} -Wl,--thinlto-cache-dir="$here/made" -Wl,--no-warn-symbol-ordering -Wl,--symbol-ordering-file="$here/all"
''')
    clang.chmod(0o755)
    return clang


def clang_for_windows(folder):
    """Where all parts of the program are put together, LLVM leaves out for Windows, until version 22, what makes vectors of numbers that are handled one
    beside the other: SLPVectorization in lld/COFF/LTO.cpp. Films took twice as long by that, and pictures longer, too. So the parts with vectors of 16 bits
    are optimized as if each were all there is, and then once more with the others. The profile has never seen a film: only what it knows to run seldom is
    made small, there and by the linker."""
    source, clang = folder / 'clang.c', folder / 'clang.exe'
    source.write_text(r'''
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>
static int run(const char *more, const char *out, const char *words, const char *in) {
    static char line[65536];
    STARTUPINFOA how;
    PROCESS_INFORMATION it;
    DWORD code = 1;
    snprintf(line, sizeof line, "\"%s\" %s%s%s%s", CLANG, more, out, words, in);
    GetStartupInfoA(&how);
    if (!CreateProcessA(CLANG, line, 0, 0, 1, 0, 0, 0, &how, &it)) return 1;
    WaitForSingleObject(it.hProcess, INFINITE);
    GetExitCodeProcess(it.hProcess, &code);
    return code;
}
static int has(const char *name, const char *what) {
    FILE *file = strstr(name, ".ll") ? fopen(name, "rb") : 0;
    if (!file) return 0;
    fseek(file, 0, SEEK_END);
    long size = ftell(file);
    char *text = calloc(size + 1, 1);
    rewind(file);
    fread(text, 1, size, file);
    fclose(file);
    return strstr(text, what) != 0;
}
static void leave_out(char *words, const char *word) {
    char *at = strstr(words, word);
    if (at) memset(at, ' ', strcspn(at, " "));
}
int main(int count, char **all) {
    static char again[65536], between[4096];
    char *words = GetCommandLineA(), *in = all[count - 1], *out = "";
    words += *words == '"' ? strcspn(words + 1, "\"") + 2 : strcspn(words, " ");
    if (!strstr(words, " -c ")) return run("", "", words, " -Wl,/mllvm:-pgso-cold-code-only -Wl,/mllvm:-cgp-max-address-users-to-scan=100000");
    if (!strstr(words, "-flto=thin") || !has(in, " x i16>")) return run("", "", words, "");
    for (int i = 1; i < count; i++) if (!strcmp(all[i], "-o")) out = all[i + 1];
    snprintf(between, sizeof between, "%s.bc", out);
    strcpy(again, words);
    leave_out(again, "-fprofile-use=");
    leave_out(again, in);
    leave_out(words, "-flto=thin");
    leave_out(words, "-o ");
    leave_out(words, out);
    int code = run("-mllvm -pgso-cold-code-only -emit-llvm -o ", between, words, "");
    if (!code) code = run("", "", again, between);
    DeleteFileA(between);
    return code;
}
''')
    real = pathlib.Path(shutil.which('clang')).as_posix()
    # Without the time in it: Blood names the parts of the program after this file, and by their names the linker decides a little here and there.
    subprocess.run(['clang', '-O1', '-Wno-deprecated-declarations', '-Wl,/Brepro', f'-DCLANG="{real}"', source, '-o', clang], check=True)
    return clang


def loosened(elf):
    """The program without its need for glibc 2.38: that is only for a new version of fmod, and the old one gives the same."""
    elf = bytearray(elf)
    sections = [struct.unpack_from('<IIQQQQIIQQ', elf, struct.unpack_from('<Q', elf, 40)[0] + 64 * i) for i in range(struct.unpack_from('<H', elf, 60)[0])]
    versions_needed = 0x6FFFFFFE
    _, _, _, _, at, _, link, files, _, _ = next(s for s in sections if s[1] == versions_needed)
    names, size = sections[link][4:6]
    old = elf.index(OLDEST[0], names, names + size) - names
    for _ in range(files):
        _, count, library, first, following = struct.unpack_from('<HHIII', elf, at)
        entry = at + first
        for _ in range(count):
            _, flags, number, name, more = struct.unpack_from('<IHHII', elf, entry)
            if elf.startswith(b'libm.so.6\0', names + library) and elf.startswith(b'GLIBC_2.38\0', names + name):
                # The hash that the loader looks for goes with the name.
                struct.pack_into('<IHHII', elf, entry, OLDEST[1], flags, number, old, more)
            entry += more
        at += following
    return elf


def drawn(hemo, size, margin=0):
    """The icon as a PNG of this size, drawn by the browser itself. With a margin it has the shadow of icons on macOS, too."""
    svg = base64.b64encode((HERE / 'brand/icon.svg').read_bytes()).decode()
    script = f'''(async () => {{
        const image = new Image, canvas = document.createElement('canvas')
        image.src = 'data:image/svg+xml;base64,{svg}'
        await image.decode()
        canvas.width = canvas.height = {size}
        const c = canvas.getContext('2d')
        if ({margin}) {{
            c.shadowColor = 'rgba(0, 0, 0, 0.3)'
            c.shadowOffsetY = {size} * 10 / 1024
            c.shadowBlur = {size} * 24 / 1024
        }}
        c.drawImage(image, {margin}, {margin}, {size - 2 * margin}, {size - 2 * margin})
        return canvas.toDataURL()
    }})()'''
    said = subprocess.run([hemo, '--once', 'open', 'about:blank', 'then', 'eval', script], check=True, capture_output=True, text=True).stdout
    return base64.b64decode(re.search(r'data:image/png;base64,([\w+/=]+)', said)[1])


def mac_app(folder, hemo):
    """Hemoglobin.app, signed for itself: that is enough for whoever gets it with install.sh. For a download with a browser an account of Apple has
    to sign it: .github/notarize.sh."""
    app, icons = folder / 'Hemoglobin.app', folder / 'Hemoglobin.iconset'
    for path in app / 'Contents/MacOS', app / 'Contents/Resources', icons:
        path.mkdir(parents=True)
    shutil.copy(hemo, app / 'Contents/MacOS/hemo')
    for path, name in LICENCES:
        shutil.copy(HERE / name, app / 'Contents/Resources')
    # Apple's grid leaves 100 of 1024 pixels free on each side. Smaller icons are missing on purpose: macOS makes them from these, while since
    # version 26 it puts any that it is given onto a pale plate.
    for size, margin in (128, 12), (256, 25), (512, 50), (1024, 100):
        picture = drawn(hemo, size, margin)
        if size < 1024:
            (icons / f'icon_{size}x{size}.png').write_bytes(picture)
        if size > 128:
            (icons / f'icon_{size // 2}x{size // 2}@2x.png').write_bytes(picture)
    subprocess.run(['iconutil', '-c', 'icns', icons, '-o', app / 'Contents/Resources/Hemoglobin.icns'], check=True)
    version = re.search(r'VERSION: str = "(.+)"', (HERE / 'browser/browser.blood').read_text(encoding='utf-8'))[1]
    kinds = [
        ('Web page', 'Default', ['public.html', 'public.xhtml']), ('PDF document', 'Alternate', ['com.adobe.pdf']),
        ('Picture', 'Alternate', ['public.svg-image', 'public.png', 'public.jpeg', 'com.compuserve.gif', 'org.webmproject.webp', 'public.avif', 'com.microsoft.bmp', 'com.microsoft.ico']),
    ]
    (app / 'Contents/Info.plist').write_bytes(plistlib.dumps({
        'CFBundleDevelopmentRegion': 'en', 'CFBundleExecutable': 'hemo', 'CFBundleIconFile': 'Hemoglobin', 'CFBundleIdentifier': 'io.hemoglobin.hemo',
        'CFBundleInfoDictionaryVersion': '6.0', 'CFBundleName': 'Hemoglobin', 'CFBundlePackageType': 'APPL', 'CFBundleShortVersionString': version, 'CFBundleVersion': version,
        'LSMinimumSystemVersion': platform.mac_ver()[0].split('.')[0] + '.0', 'NSHighResolutionCapable': True, 'NSRequiresAquaSystemAppearance': False,
        'NSLocalNetworkUsageDescription': 'Without it no website on your own network opens, such as that of your router.',
        'NSDownloadsFolderUsageDescription': 'Files that you download are kept there.',
        # macOS shows these when it asks. Without them it ends whoever wants to see or hear something.
        'NSCameraUsageDescription': 'It goes to websites that you let use your camera, and to no others.',
        'NSMicrophoneUsageDescription': 'It goes to websites that you let use your microphone, and to no others.',
        'NSLocationUsageDescription': 'It goes to websites that you let know it, and to no others.',
        'CFBundleURLTypes': [{'CFBundleURLName': 'Website', 'CFBundleTypeRole': 'Viewer', 'CFBundleURLSchemes': ['http', 'https']}],
        'CFBundleDocumentTypes': [{'CFBundleTypeName': name, 'CFBundleTypeRole': 'Viewer', 'LSHandlerRank': rank, 'LSItemContentTypes': types} for name, rank, types in kinds],
    }))
    # Without these macOS doesn't even ask the user.
    rights = folder / 'rights.plist'
    rights.write_bytes(plistlib.dumps({'com.apple.security.device.camera': True, 'com.apple.security.device.audio-input': True, 'com.apple.security.personal-information.location': True}))
    subprocess.run(['codesign', '--force', '--sign', '-', '--options', 'runtime', '--entitlements', rights, app], check=True)
    return app


def box(name, value=b'', inner=(), is_text=False):
    """What the version of a program for Windows is made of: a name, a value, and more of these, each from a multiple of four on."""
    out = b''
    for part in (name + '\0').encode('utf-16le'), value, *inner:
        out += bytes(-(6 + len(out)) % 4 if out else 0) + part
    return struct.pack('<HHH', 6 + len(out), len(value) // 2 if is_text else len(value), is_text) + out


def dress(hemo, draws):
    """Gives the program for Windows its icon, which `draws` draws, a name for lists of programs, and a start without a terminal."""
    import ctypes
    from ctypes import c_void_p, c_uint16, c_uint32
    kernel = ctypes.WinDLL('kernel32')
    kernel.BeginUpdateResourceW.restype = c_void_p
    kernel.BeginUpdateResourceW.argtypes = [ctypes.c_wchar_p, c_uint32]
    kernel.UpdateResourceW.argtypes = [c_void_p, c_void_p, c_void_p, c_uint16, ctypes.c_char_p, c_uint32]
    kernel.EndUpdateResourceW.argtypes = [c_void_p, c_uint32]
    version = re.search(r'VERSION: str = "(.+)"', (HERE / 'browser/browser.blood').read_text(encoding='utf-8'))[1]
    sizes = [16, 20, 24, 32, 40, 48, 64, 256]
    pictures = [drawn(draws, size) for size in sizes]
    icons, group, about, manifest, any_language, english = 3, 14, 16, 24, 0, 0x409
    entries = b''.join(struct.pack('<BBBBHHIH', size % 256, size % 256, 0, 0, 1, 32, len(png), i + 1) for i, (size, png) in enumerate(zip(sizes, pictures)))
    a, b, c = map(int, version.split('.'))
    fixed = struct.pack('<13I', 0xFEEF04BD, 0x10000, a << 16 | b, c << 16, a << 16 | b, c << 16, 0x3F, 0, 0x40004, 1, 0, 0, 0)
    words = {'FileDescription': 'Hemoglobin', 'ProductName': 'Hemoglobin', 'FileVersion': version, 'ProductVersion': version, 'OriginalFilename': 'hemo.exe'}
    said = [box(name, (text + '\0').encode('utf-16le'), is_text=True) for name, text in words.items()]
    everything = box('VS_VERSION_INFO', fixed, [box('StringFileInfo', inner=[box('040904B0', inner=said, is_text=True)], is_text=True), box('VarFileInfo', inner=[box('Translation', struct.pack('<HH', english, 1200))], is_text=True)])
    # Whoever starts this file from a folder got a terminal first, which nobody needs, and on Windows 11 that took longer than all the rest of the start. Since 24H2 a program can say that it wants
    # none, and in a terminal that is there it writes as before. https://learn.microsoft.com/windows/console/console-allocation-policy
    wants = re.search(rb'<\?xml[^<]*<assembly.*?</assembly>', hemo.read_bytes(), re.S)[0].decode()
    wants = wants.replace('</windowsSettings>', '<consoleAllocationPolicy xmlns="http://schemas.microsoft.com/SMI/2024/WindowsSettings">detached</consoleAllocationPolicy></windowsSettings>')
    assert 'detached' in wants, 'the manifest of the compiler looks different now'
    parts = [*((icons, i + 1, any_language, png) for i, png in enumerate(pictures)), (group, 1, any_language, struct.pack('<HHH', 0, 1, len(sizes)) + entries), (about, 1, any_language, everything), (manifest, 1, english, wants.encode())]
    # It has just run to draw those, and as long as that isn't quite over, or somebody looks for viruses in it, nobody can write there.
    for _ in range(100):
        update = kernel.BeginUpdateResourceW(str(hemo), 0)
        if update and all(kernel.UpdateResourceW(update, kind, number, language, data, len(data)) for kind, number, language, data in parts) and kernel.EndUpdateResourceW(update, 0):
            return
        time.sleep(0.2)
    sys.exit('Windows writes no icon into the program')


def fill(app, hemo):
    def put(path, data):
        (app / path).parent.mkdir(parents=True, exist_ok=True)
        (app / path).write_bytes(data)

    put('usr/bin/hemo', loosened(hemo.read_bytes()))
    (app / 'usr/bin/hemo').chmod(0o755)
    for path, name in LICENCES:
        put(SHARE / path, (HERE / name).read_bytes())
    for size in 16, 24, 32, 48, 64, 128, 256, 512:
        put(SHARE / f'icons/hicolor/{size}x{size}/apps/hemoglobin.png', drawn(hemo, size))
    for path, name in [
        ('icons/hicolor/scalable/apps/hemoglobin.svg', 'brand/icon.svg'), ('applications/hemoglobin.desktop', 'packaging/hemoglobin.desktop'),
        ('hemoglobin/Hemoglobin.py', 'packaging/Hemoglobin.py'),
    ]:
        put(SHARE / path, (HERE / name).read_bytes())
    # Software centres say from this which version it is, and of which day.
    version = re.search(r'VERSION: str = "(.+)"', (HERE / 'browser/browser.blood').read_text(encoding='utf-8'))[1]
    day = subprocess.run(['git', 'log', '-1', '--format=%cs'], cwd=HERE, check=True, capture_output=True, text=True).stdout.strip()
    about = (HERE / 'packaging/io.hemoglobin.hemo.metainfo.xml').read_text(encoding='utf-8')
    put(SHARE / 'metainfo/io.hemoglobin.hemo.metainfo.xml', about.replace('<releases/>', f'<releases><release version="{version}" date="{day}"/></releases>').encode())
    # What the runtime starts, and what file managers and launchers look for.
    if CPU == 'x86_64' and os.environ.get('BLOOD_CPU', '') in ('', 'x86-64-v3'):
        put('AppRun', (HERE / 'packaging/AppRun').read_bytes())
        (app / 'AppRun').chmod(0o755)
    else:
        (app / 'AppRun').symlink_to('usr/bin/hemo')
    (app / 'hemoglobin.desktop').symlink_to(SHARE / 'applications/hemoglobin.desktop')
    (app / 'hemoglobin.png').symlink_to(SHARE / 'icons/hicolor/256x256/apps/hemoglobin.png')
    (app / '.DirIcon').symlink_to('hemoglobin.png')


def main():
    options = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    options.add_argument('folder', nargs='?', default='.')
    options.add_argument('--arm', action='store_true', help='the program for Windows on ARM: FOLDER gets hemo.exe alone, and where that runs, the same again packs it')
    options.add_argument('--without-profile', action='store_true', help='a slower program, for a trial where the profile or a clang for it is missing')
    asked = options.parse_args()
    if asked.without_profile:
        PROFILES.clear()
    out = pathlib.Path(asked.folder).resolve()
    out.mkdir(parents=True, exist_ok=True)
    if MAC:
        archive = out / f'Hemoglobin-macos-{CPU}.zip'
        with tempfile.TemporaryDirectory() as folder:
            app = mac_app(pathlib.Path(folder), built(pathlib.Path(folder)))
            subprocess.run(['ditto', '-c', '-k', '--norsrc', '--keepParent', app, archive], check=True)
        print(f'{archive}: {archive.stat().st_size / 1e6:.1f} MB')
        return
    if WINDOWS:
        cpu = 'aarch64' if asked.arm else 'x86_64'
        archive, bare = out / f'hemoglobin-windows-{cpu}.zip', out / 'hemo.exe'
        if asked.arm and not bare.exists():
            with tempfile.TemporaryDirectory() as folder:
                shutil.copy(built(pathlib.Path(folder), cpu), bare)
            return
        with tempfile.TemporaryDirectory() as folder, zipfile.ZipFile(archive, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as packed:
            # It draws its own icon, so what is for ARM is packed on such a computer.
            hemo = pathlib.Path(shutil.move(bare, folder)) if asked.arm else built(pathlib.Path(folder), cpu)
            dress(hemo, hemo)
            for file in hemo, HERE / 'packaging/remove.ps1', *(HERE / name for _, name in LICENCES):
                packed.writestr(zipfile.ZipInfo(file.name), file.read_bytes(), zipfile.ZIP_DEFLATED, 9)
        print(f'{archive}: {archive.stat().st_size / 1e6:.1f} MB')
        return
    archive, image = out / f'hemoglobin-linux-{CPU}.tar.gz', out / f'Hemoglobin-{CPU}.AppImage'
    head = runtime()
    with tempfile.TemporaryDirectory() as folder:
        folder = pathlib.Path(folder)
        app, packed = folder / 'app', folder / 'packed'
        fill(app, built(folder))
        subprocess.run(['tar', '--sort=name', '--owner=0', '--group=0', '--numeric-owner', '--mtime=@0', '-I', 'gzip -9n', '-C', app / 'usr', '-cf', archive, 'bin', 'share'], check=True)
        subprocess.run(['mksquashfs', app, packed, '-root-owned', '-noappend', '-comp', 'zstd', '-Xcompression-level', '19', '-all-time', '0', '-mkfs-time', '0', '-quiet', '-no-progress'], check=True)
        image.write_bytes(head + packed.read_bytes())
    image.chmod(0o755)
    for file in archive, image:
        print(f'{file}: {file.stat().st_size / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
