#!/bin/sh
# Installs Blood for a workflow, in the version of workspace.blood.
set -eu
kind=tar.gz sums='shasum -a 256'
case $(uname -sm) in
    'Linux x86_64') for=linux-x86_64 sum=634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab ;;
    'Linux aarch64') for=linux-arm64 sum=db755c912a1de54152ba1cb7bebcc0cf7266356416df4f29e650df3bae96a387 ;;
    'Darwin arm64') for=macos-arm64 sum=302e8fa1c7cdf15822870f8c4577eb7fd1f4796f06beedba6f545f2ac55007ed ;;
    MINGW*x86_64) for=windows-x86_64 sum=cd2afe5aeeb4a63d72cf7800b27bb349a99b069ddbae7592852778dbf9fddbec kind=zip sums=sha256sum ;;
esac
version=0.0.30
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
