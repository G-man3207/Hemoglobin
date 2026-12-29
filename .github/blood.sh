#!/bin/sh
# Installs Blood for a workflow, in the version of workspace.blood.
set -eu
kind=tar.gz sums='shasum -a 256'
case $(uname -sm) in
    'Linux x86_64') for=linux-x86_64 sum=0c5e90877eda2a174500dbe02f37b35b0c5e771a7e60919b3eb42cb517fd7e84 ;;
    'Linux aarch64') for=linux-arm64 sum=68a0dd09f4386ee8a39c4120857e015fc94afa1830ca98341bb7a0fb294b2249 ;;
    'Darwin arm64') for=macos-arm64 sum=d480f13c805a11a829297fd5dcc9cb0cef71fbcbbacae87725dd3edaabdbe566 ;;
    MINGW*x86_64) for=windows-x86_64 sum=5a1b0c39c73243f5371d05e60f9f9880255f1d8e3b5069a86c4c77f4bf81b914 kind=zip sums=sha256sum ;;
esac
version=0.0.25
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
