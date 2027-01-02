#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -Wno-deprecated-declarations -Wno-undeclared-selector -framework Cocoa -framework ApplicationServices -o /tmp/ids13 $P/ids13.m 2>&1 | grep error
for way in 1; do echo "=== way $way on $(sw_vers -productVersion)"; (/tmp/ids13 app $way > out/app$way.txt 2>&1) & sleep 3; pid=$(pgrep -f "ids13 app" | head -1); /tmp/ids13 $pid | cut -c1-500; kill $pid; sleep 1; done; true
