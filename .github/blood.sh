#!/bin/sh
# Installs Blood for a workflow, in the version of workspace.blood.
set -eu
kind=tar.gz sums='shasum -a 256'
case $(uname -sm) in
    'Linux x86_64') for=linux-x86_64 sum=48d8559540831112ae35d5699db990eec5176566eee8e3ac29505fd34e62c1e6 ;;
    'Linux aarch64') for=linux-arm64 sum=5dfb7513c951b806aa32caf6c2bfedefd07e509571634624f5f27062ad219870 ;;
    'Darwin arm64') for=macos-arm64 sum=d057a989731a975d68da322a5cee546b72dff5a0553ae9a7df0bf3cdbe2bf028 ;;
    MINGW*x86_64) for=windows-x86_64 sum=99ce754484151e748bb0a02d67c5e2889c25ba56f1b1a805a28bc4d96d3f3cbb kind=zip sums=sha256sum ;;
esac
version=0.0.26
grep -q "toolchain: \"$version\"" workspace.blood
mkdir "$RUNNER_TEMP/blood"
cd "$RUNNER_TEMP/blood"
curl -fsSL --retry 3 -o "blood.$kind" "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-$for.$kind"
echo "$sum  blood.$kind" | $sums -c
case $kind in
    zip) "$SYSTEMROOT/System32/tar.exe" -xf blood.zip && cygpath -w "$PWD/bin" >> "$GITHUB_PATH" ;;
    *) tar -xzf blood.tar.gz && echo "$PWD" >> "$GITHUB_PATH" ;;
esac
rm "blood.$kind"
