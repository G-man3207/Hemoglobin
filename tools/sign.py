#!/usr/bin/env python3
"""Signs a draft release: checks where the seven files come from, writes SHA256SUMS and its Ed25519 signature, and uploads both.

    tools/sign.py VERSION FOLDER KEY_FILE

FOLDER holds the seven files of the draft release:
    hemoglobin-linux-x86_64.tar.gz, hemoglobin-linux-aarch64.tar.gz,
    Hemoglobin-x86_64.AppImage, Hemoglobin-aarch64.AppImage,
    hemoglobin-windows-x86_64.zip, hemoglobin-windows-aarch64.zip, Hemoglobin-macos-arm64.zip

KEY_FILE is an Ed25519 private key in PEM form, kept outside of the repository (openssl genpkey -algorithm ED25519 -out KEY_FILE).
Its public half goes into RELEASE_KEYS in browser/newer.blood, as 64 lowercase hex digits:
    openssl pkey -in KEY_FILE -pubout -outform DER | tail -c 32 | od -An -tx1 | tr -d ' \\n'
browser/newer.blood pins two public keys: the one in use and one in reserve, so a release signed with either is accepted.

SHA256SUMS starts with `# version VERSION`, then one `<sha256>  <name>` line for each of the seven files. SHA256SUMS.sig is the
64 raw bytes of the Ed25519 signature over the exact bytes of SHA256SUMS.
"""
import hashlib
import pathlib
import re
import subprocess
import sys

REPO = 'G-man3207/Hemoglobin'
FILES = (
    'hemoglobin-linux-x86_64.tar.gz',
    'hemoglobin-linux-aarch64.tar.gz',
    'Hemoglobin-x86_64.AppImage',
    'Hemoglobin-aarch64.AppImage',
    'hemoglobin-windows-x86_64.zip',
    'hemoglobin-windows-aarch64.zip',
    'Hemoglobin-macos-arm64.zip',
)


def run(argv):
    subprocess.run(argv, check=True)


def main():
    if len(sys.argv) != 4:
        sys.exit('Usage: tools/sign.py VERSION FOLDER KEY_FILE')
    version = sys.argv[1][1:] if sys.argv[1].startswith('v') else sys.argv[1]
    if not re.fullmatch(r'\d+\.\d+\.\d+', version):
        sys.exit(f'Hemoglobin: {sys.argv[1]} is not a version such as 0.3.2')
    folder = pathlib.Path(sys.argv[2])
    key = pathlib.Path(sys.argv[3])
    if not key.is_file():
        sys.exit(f'Hemoglobin: there is no key file {key}')
    missing = [name for name in FILES if not (folder / name).is_file()]
    if missing:
        sys.exit('Hemoglobin: the folder lacks ' + ', '.join(missing))
    for name in FILES:
        run(['gh', 'attestation', 'verify', str(folder / name), '-R', REPO, '--source-ref', f'refs/tags/v{version}'])
    lines = [f'# version {version}\n']
    for name in FILES:
        digest = hashlib.sha256((folder / name).read_bytes()).hexdigest()
        lines.append(f'{digest}  {name}\n')
    sums = folder / 'SHA256SUMS'
    sig = folder / 'SHA256SUMS.sig'
    sums.write_text(''.join(lines), encoding='utf-8')
    run(['openssl', 'pkeyutl', '-sign', '-inkey', str(key), '-rawin', '-in', str(sums), '-out', str(sig)])
    if sig.stat().st_size != 64:
        sys.exit('Hemoglobin: the key did not make an Ed25519 signature')
    tag = 'v' + version
    run(['gh', 'release', 'upload', tag, str(sums), str(sig), '-R', REPO, '--clobber'])
    print(f'Signed {tag}: SHA256SUMS and SHA256SUMS.sig are on the release.')


if __name__ == '__main__':
    main()
