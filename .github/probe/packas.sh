#!/bin/bash
mkdir -p out; sw_vers -productVersion; clang --version | head -1; X=$PWD/.github/probe/use-this.xz
if [ -f $X ]; then mkdir -p pgo-in; cp $X pgo-in/hemo-darwin-arm64.profdata.xz; sed -i '' "s|^PROFILE = .*|PROFILE = 'file://$PWD/pgo-in/'|" tools/pack.py; sum=$(shasum -a 256 $X | cut -c1-64); sed -i '' "s|\('hemo-darwin-arm64.profdata.xz': '\)[0-9a-f]*|\1$sum|" tools/pack.py; fi; grep "^PROFILE = \|darwin-arm64.profdata" tools/pack.py
/usr/bin/time -l python3 tools/pack.py out > /tmp/said.txt 2>&1; echo "packed: $?"; grep -v 'maximum resident\|^ *0 ' /tmp/said.txt | tail -30 | cut -c1-240; ls -l out
ditto -xk out/Hemoglobin-macos-arm64.zip /tmp/r && cp /tmp/r/Hemoglobin.app/Contents/MacOS/hemo hemo && ls -l hemo && ./hemo --version
