# take-plugins.py REF: the plugins of docs/plugins.md, as they stand there, and those of plugin/examples, both out of REF, into doc/ and examples/ beside this file. So what the page tells is what gets tried.
import os, re, shutil, subprocess, sys
R, D = '/root/Hemoglobin', os.path.dirname(os.path.abspath(__file__)); ref = sys.argv[1]
git = lambda *a: subprocess.run(['git', '-C', R, *a], capture_output=True, check=True).stdout.decode()
def put(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True); open(path, 'w', newline='\n').write(text)
for x in 'doc', 'examples': shutil.rmtree(os.path.join(D, x), ignore_errors=True)
name, file = None, None
for line in git('show', ref + ':docs/plugins.md').split('\n') + ['']:
    for m in re.finditer(r'[Ff]older `([a-z-]+)`', line): name = m[1]
    if not line.startswith('    '):
        if line.strip():
            if file and got: put(os.path.join(D, 'doc', name_of, file), '\n'.join(got).rstrip() + '\n')
            file, got = None, []
        elif file and got: got.append('')
        for m in re.finditer(r'`(plugin\.json|page\.css|main\.js)`', line):
            if line.rstrip().endswith(':') or line.startswith(('and `', 'Make a folder')): file, name_of, got = m[1], name, []
    elif file: got.append(line[4:])
    if line.startswith('## Minute 9'): break
for f in git('ls-tree', '-r', '--name-only', ref, 'plugin/examples').split():
    if f.count('/') == 3: put(os.path.join(D, f[len('plugin/'):]), git('show', ref + ':' + f))
for top, _, files in os.walk(D):
    for f in files:
        if '/doc/' in top + '/' or '/examples/' in top + '/': print(os.path.relpath(os.path.join(top, f), D), os.path.getsize(os.path.join(top, f)))
