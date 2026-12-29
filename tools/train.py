#!/usr/bin/env python3
"""Makes the profile that tools/pack.py builds releases with: how often each part of the program runs while it goes through Speedometer and some
websites. With that, clang keeps what runs all the time close together and in registers, which takes a tenth or more off the work.

    tools/train.py [FOLDER]

Needs blood, clang, llvm-profdata of the same version, and the network. A function that changed later is built as if there were no profile, so a
new one is worth it only now and then, and a compiler of another version may not know what to do with it.
"""
import argparse
import lzma
import pathlib
import platform
import re
import shutil
import subprocess
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent.parent
# A page that is locked in can't write down what it counted, nor one that is stopped before its end, nor a browser that leaves at once. So these
# builds, in a copy of the source that goes away again, do none of that, and a page ends because its socket is closed. Nothing in the program itself
# can turn that off.
CHANGES = [
    ('child.blood', '(try lock_in(has_trays)) is .Err(e)', 'Result<(), std.os.Errno>.Ok(()) is .Err(e)'),
    ('process.blood', '    let _ = std.sys.ProcSys.kill(c.pid, 9)\n', ''),
    ('process.blood', '    let _ = c.end()\n    std.sys.close_raw(c.fd)\n', '    std.sys.close_raw(c.fd)\n    let _ = c.end()\n'),
    ('browser.blood', '                if ends_all { std.sys.ProcSys._exit(0) }\n', ''),
]
SPEEDOMETER = 'https://browserbench.org/Speedometer3.1/?iterationCount=4&startAutomatically'
WEBSITES = '''en.wikipedia.org/wiki/Blood github.com/nodejs/node www.bbc.com www.theguardian.com www.youtube.com
developer.mozilla.org/en-US/docs/Web/HTML www.apple.com www.cnn.com www.microsoft.com www.amazon.com www.booking.com www.airbnb.com www.svt.se
www.aftonbladet.se techcrunch.com www.theverge.com react.dev/learn vuejs.org tailwindcss.com stripe.com www.notion.com www.spiegel.de
store.steampowered.com docs.python.org/3/library/functions.html'''.split()


def main():
    options = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    options.add_argument('folder', nargs='?', default='.')
    out = pathlib.Path(options.parse_args().folder).resolve() / f'hemo-{platform.system()}-{platform.machine()}.profdata.xz'.lower()
    out.parent.mkdir(parents=True, exist_ok=True)
    beside = pathlib.Path(shutil.which('clang')).resolve().parent / 'llvm-profdata'
    merge = beside if beside.exists() else shutil.which('llvm-profdata') or sys.exit(f'There is no llvm-profdata, neither {beside} nor in the PATH')
    with tempfile.TemporaryDirectory() as folder:
        source, counts, hemo = (pathlib.Path(folder) / name for name in ('source', 'counts', 'hemo'))
        shutil.copytree(HERE, source, ignore=shutil.ignore_patterns('.git', '.blood', '.work'))
        for name, old, new in CHANGES:
            text = (source / name).read_text()
            if text.count(old) != 1:
                sys.exit(f'{name} no longer has {old.strip()} once: change tools/train.py as well')
            (source / name).write_text(text.replace(old, new))
        subprocess.run(['blood', 'build', 'hemo.main', '--lto', 'thin', '--pgo', f'generate={counts}', '-o', hemo], check=True, cwd=source)

        def train(url, *then, seconds):
            """Answers what the browser said"""
            try:
                return subprocess.run([hemo, '--session', 'train', '--once', 'open', url, *then], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=seconds).stdout.decode(errors='replace')
            except subprocess.TimeoutExpired:
                print(f'{url} took too long', file=sys.stderr)
                return ''

        # Most of what is learnt comes from here. On a machine with too much to do it can take longer, and half of it makes a bad profile. So it has to say itself
        # that it is through.
        said = train(SPEEDOMETER, 'then', 'wait', 'script=benchmarkClient._hasResults', '1750000', 'then', 'eval', "'It went ' + benchmarkClient._measuredValuesList.length + ' rounds'", seconds=1800)
        if 'It went 4 rounds' not in said:
            sys.exit(f'Speedometer has no result, and a profile without it is worse than the last one: {said[-600:]}')
        for site in WEBSITES:
            train(f'https://{site}', *'then wait 4000 then scroll down then scroll down then screenshot'.split(), f'{folder}/page.png', seconds=60)
        subprocess.run([merge, 'merge', '-sparse', '-o', f'{folder}/profile', *counts.glob('*.profraw')], check=True)
        # Once the page of Speedometer ended without writing down what it had counted, and releases with that profile were 5 % slower.
        said = subprocess.run([merge, 'show', f'{folder}/profile'], stdout=subprocess.PIPE, check=True).stdout.decode()
        if int(re.search(r'Maximum internal block count: (\d+)', said)[1]) < 700_000_000:
            sys.exit(f'What Speedometer did is not in the profile: {said}')
        out.write_bytes(lzma.compress(pathlib.Path(folder, 'profile').read_bytes(), preset=9))
    print(f'{out}: {out.stat().st_size / 1e6:.1f} MB')


main()
