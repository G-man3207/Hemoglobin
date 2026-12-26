#!/bin/sh
# Installs Blood for a workflow, in the version of workspace.blood.
set -eu
kind=tar.gz sums='shasum -a 256'
case $(uname -sm) in
    'Linux x86_64') for=linux-x86_64 sum=22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a ;;
    'Linux aarch64') for=linux-arm64 sum=d91624e00ac7560d213b17b6e0e44bd147710971a15a4fbd6985bf6efb506d7e ;;
    'Darwin arm64') for=macos-arm64 sum=f211878a859e2c230a952092a10b07979783afc18d68ab321f4ea927c3e34355 ;;
    MINGW*x86_64) for=windows-x86_64 sum=5db3eb5c56217271f373b0000e5e6f8943a2eb22bf043af9d9da8aa95a2869dc kind=zip sums=sha256sum ;;
esac
version=0.0.23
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
