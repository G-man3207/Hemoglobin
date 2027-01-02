#!/usr/bin/env python3
"""Makes the profile that tools/pack.py builds releases with: how often each part of the program runs while it goes through Speedometer and some
websites. With that, clang keeps what runs all the time close together and in registers, which takes a tenth or more off the work. On Linux it also
makes a list of the functions that a start with a window runs and, below an empty line, of all others that ran.

    tools/train.py [FOLDER]

Needs blood, clang, llvm-profdata of the same version, the network, and on Linux an X11 and a Wayland desktop, as a window has functions of its own for each.
Where there are none: `weston --backend=headless --socket=wayland-9 &` and then `WAYLAND_DISPLAY=wayland-9 xvfb-run tools/train.py`. A function that
changed later is built as if there were no profile, so a new one is the last thing before a release: with one of its very source 0.7.3 was 1 % quicker in
Speedometer than with that of an hour before. A compiler of another version may not know what to do with it.
"""
import argparse
import lzma
import os
import pathlib
import platform
import re
import shutil
import subprocess
import sys
import tempfile
import time

import pack

HERE = pathlib.Path(__file__).resolve().parent.parent
# A page that is locked in can't write down what it counted, nor one that is stopped before its end, nor a browser that leaves at once. So these
# builds, in a copy of the source that goes away again, do none of that, and a page ends because its socket is closed. Nothing in the program itself
# can turn that off. A page that writes just then would be gone by SIGPIPE before it has written that down, so they are all started with
# `restore_signals=False`: Python ignores that signal, and so does whoever it starts like that, and whoever they start.
CHANGES = [
    ('processes/child.blood', '(try lock_in(has_trays)) is .Err(e)', 'Result<(), std.os.Errno>.Ok(()) is .Err(e)'),
    ('processes/process.blood', '    let _ = std.sys.ProcSys.kill(c.pid, 9)\n', ''),
    ('processes/process.blood', '    let _ = c.end()\n    std.sys.close_raw(c.fd)\n', '    std.sys.close_raw(c.fd)\n    let _ = c.end()\n'),
    ('browser/browser.blood', '                if ends_all { std.sys.ProcSys._exit(0) }\n', ''),
]
# On Windows the browser locks a page in before that runs, the end of its job ends a page, and a page leaves at once: only `exit` of the C library writes down what it counted. Elsewhere that is so for pages with Workers alone,
# and with those counted, too, no release was quicker (1 January 2027).
WINDOWS_CHANGES = [
    ('processes/process.blood', 'how == "--page" || how == FILMS)?', 'false)?'),
    ('processes/appcontainer.blood', 'begin_on_windows(program, how, env, sheet, trays, true)?', 'begin_on_windows(program, how, env, sheet, trays, false)?'),
    ('processes/appcontainer.blood', 'if is_locked { reads | writes } else { reads }', 'reads | writes'),
    ('processes/appcontainer.blood', '{ others_go | ends_with_us }', '{ others_go }'),
    ('processes/child.blood', '(try find_locks()) is .Err(_)', 'Result<(), std.os.Errno>.Ok(()) is .Err(_)'),
    ('processes/child.blood', 'crew.has_begun) { std.sys.Process.exit(0) }', 'crew.has_begun) { Paper.exit(0) }'),
    ('processes/sheet.blood', '    fn copy(to: u64, from: u64, bytes: u64) -> u64 = "memcpy"\n', '    fn copy(to: u64, from: u64, bytes: u64) -> u64 = "memcpy"\n    fn exit(status: i32) = "exit"\n'),
    ('package.blood', '"write", "_exit", ', '"write", "_exit", "exit", '),
]
SPEEDOMETER = 'https://browserbench.org/Speedometer3.1/?iterationCount=4&startAutomatically'
WEBSITES = '''en.wikipedia.org/wiki/Blood github.com/nodejs/node www.bbc.com www.theguardian.com www.youtube.com
developer.mozilla.org/en-US/docs/Web/HTML www.apple.com www.cnn.com www.microsoft.com www.amazon.com www.booking.com www.airbnb.com www.svt.se
www.aftonbladet.se techcrunch.com www.theverge.com react.dev/learn vuejs.org tailwindcss.com stripe.com www.notion.com www.spiegel.de
store.steampowered.com docs.python.org/3/library/functions.html'''.split()

# These paint and unpack all the time beside a page, some of it more often than anything else runs. What they counted is divided by so much, or clang
# would take what scripts, styles and layout do for something that hardly happens, and make it small instead of quick.
LESS = {'engine_gl': 20, 'engine_media': 5}
# Of the many steps of its loop websites take a few, and clang moves the others away. Without a word about them programs run 6 to 25 % quicker on x86-64, and 2 to 3 % slower on ARM.
UNSAID = 'engine_wasm'


def main():
    options = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    options.add_argument('folder', nargs='?', default='.')
    out = pathlib.Path(options.parse_args().folder).resolve() / f'hemo-{platform.system()}-{"x86_64" if pack.WINDOWS else platform.machine()}.profdata.xz'.lower()
    out.parent.mkdir(parents=True, exist_ok=True)
    desks = ['DISPLAY', 'WAYLAND_DISPLAY'] if platform.system() == 'Linux' else []
    if not all(map(os.environ.get, desks)):
        sys.exit('A window needs both an X11 and a Wayland desktop: tools/train.py --help')
    beside = pathlib.Path(shutil.which('clang')).resolve().parent / 'llvm-profdata'
    merge = beside if beside.exists() else shutil.which('llvm-profdata') or sys.exit(f'There is no llvm-profdata, neither {beside} nor in the PATH')
    # On Windows nobody can take away what a page that is slow to end still has open.
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        source, counts, hemo = (pathlib.Path(folder) / name for name in ('source', 'counts', 'hemo.exe' if pack.WINDOWS else 'hemo'))
        shutil.copytree(HERE, source, ignore=shutil.ignore_patterns('.git', '.blood', '.work'))
        for name, old, new in CHANGES + (WINDOWS_CHANGES if pack.WINDOWS else []):
            text = (source / name).read_text(encoding='utf-8')
            if text.count(old) != 1:
                sys.exit(f'{name} no longer has {old.strip()} once: change tools/train.py as well')
            (source / name).write_bytes(text.replace(old, new).encode())
        with pack.scripts_compiled(source):
            subprocess.run(['blood', 'build', 'hemo.main', '--lto', 'thin', '--pgo', f'generate={counts}', '-o', hemo], check=True, cwd=source)
        names = [name for desk in desks for name in in_window(hemo, counts, merge, desk)]

        def train(url, *then, seconds):
            """Answers what the browser said"""
            try:
                return subprocess.run([hemo, '--session', 'train', '--once', 'open', url, *then], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=seconds, restore_signals=False).stdout.decode(errors='replace')
            except subprocess.TimeoutExpired:
                print(f'{url} took too long', file=sys.stderr)
                return ''

        def merged():
            """All that was counted so far, as one profile"""
            subprocess.run([merge, 'merge', '-sparse', '-o', f'{folder}/profile', *counts.glob('*.profraw')], check=True)
            return pathlib.Path(folder, 'profile')

        # Most of what is learnt comes from here. On a machine with too much to do it can take longer, and half of it makes a bad profile. So it has to say itself
        # that it is through.
        said = train(SPEEDOMETER, 'then', 'wait', 'script=benchmarkClient._hasResults', '1750000', 'then', 'eval', "'It went ' + benchmarkClient._measuredValuesList.length + ' rounds'", seconds=1800)
        if 'It went 4 rounds' not in said:
            sys.exit(f'Speedometer has no result, and a profile without it is worse than the last one: {said[-600:]}')
        # Once its page ended without writing down what it had counted, and releases with that profile were 5 % slower. The websites run three times as much, so
        # they would hide that. On 29 December 2026 the page counted 859 million of one function, and each time that the interpreter gets quicker it is less.
        said = subprocess.run([merge, 'show', merged()], stdout=subprocess.PIPE, check=True).stdout.decode()
        if int(re.search(r'Maximum function count: (\d+)', said)[1]) < 300_000_000:
            sys.exit(f'What Speedometer did is not in the profile: {said}')
        for site in WEBSITES:
            train(f'https://{site}', *'then wait 4000 then scroll down then scroll down then screenshot'.split(), f'{folder}/page.png', seconds=60)
        profile = merged()
        ever = {*ran(merge, profile)}
        thin(merge, profile)
        out.write_bytes(lzma.compress(profile.read_bytes(), preset=9))
        if platform.system() == 'Linux':
            order = '\n'.join([*sorted({*names}), '', *sorted(ever - {*names}), ''])
            out.with_name(out.name.replace('.profdata.', '.order.')).write_bytes(lzma.compress(order.encode(), preset=9))
    print(f'{out}: {out.stat().st_size / 1e6:.1f} MB')


def thin(merge, profile):
    """Divides the counts of `LESS`, where what ran once stays something that ran, and leaves out `UNSAID`."""
    text = profile.with_name('text')
    subprocess.run([merge, 'merge', '--text', '-o', text, profile], check=True)
    functions = [x for x in text.read_text(encoding='utf-8', errors='surrogateescape').split('\n\n') if f'${UNSAID}.' not in x.split('# Func Hash:')[0]]
    for i, function in enumerate(functions):
        by = next((by for part, by in LESS.items() if f'${part}.' in function.split('# Func Hash:')[0]), 1)
        less = lambda n: str(max(int(n[0]) // by, min(int(n[0]), 1)))
        head, line, counts = function.partition('# Counter Values:')
        # Behind the counts comes what it was called with, and how often: NAME:COUNT.
        counts, kinds, called = counts.partition('# Num Value Kinds:')
        functions[i] = head + line + re.sub(r'\d+', less, counts) + kinds + re.sub(r'(?<=:)\d+$', less, called, flags=re.M)
    text.write_bytes('\n\n'.join(functions).encode(errors='surrogateescape'))
    subprocess.run([merge, 'merge', '-o', profile, text], check=True)


def ran(merge, profile):
    """The functions that a profile has."""
    said = subprocess.run([merge, 'show', '--all-functions', profile], stdout=subprocess.PIPE, check=True).stdout.decode()
    return [name.split(';')[-1] for name in re.findall(r'^  (\S.*):$', said, re.M)]


def in_window(hemo, counts, merge, desk):
    """The functions that a start with a window on this desktop runs, which the websites go without. Their counts stay out of the profile, or clang would
    make them small, as if they ran seldom."""
    alone = {name: value for name, value in os.environ.items() if name == desk or not name.endswith('DISPLAY')}
    for _ in range(3):
        window = subprocess.Popen([hemo, '--session', 'window', f'https://{WEBSITES[0]}'], restore_signals=False, env=alone)
        time.sleep(20)
        # Whoever asks a browser that isn't there gets one without a window.
        if window.poll() is not None:
            sys.exit('The window did not come')
        for step in 'scroll down', 'scroll down', 'quit':
            subprocess.run([hemo, '--session', 'window', *step.split()], timeout=90)
        window.wait(60)
        time.sleep(3)
        files = list(counts.glob('*.profraw'))
        subprocess.run([merge, 'merge', '-sparse', '-o', counts / 'window', *files], check=True)
        for file in files:
            file.unlink()
        names = ran(merge, counts / 'window')
        # Only the page unpacks the pictures of that article, and the website doesn't always answer.
        if all(any(part in name for name in names) for part in ('hemo.ui.Shell', 'image_image.jpeg')):
            return names
    sys.exit('Three times the browser or its page ended without writing down what it ran')


main()
