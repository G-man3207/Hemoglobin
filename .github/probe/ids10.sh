#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -Wno-deprecated-declarations -Wno-undeclared-selector -framework Cocoa -framework ApplicationServices -o /tmp/ids10 $P/ids10.m 2>&1 | grep error
for way in 1 2 3; do echo "=== way $way on $(sw_vers -productVersion)"; (/tmp/ids10 app $way > out/app$way.txt 2>&1) & sleep 3; pid=$(pgrep -f "ids10 app" | head -1); /tmp/ids10 $pid; head -4 out/app$way.txt; awk '{ n += $3 } END { print "  in all " n " of " 6 * NR " new things are where an old one was" }' out/app$way.txt; kill $pid; sleep 1; done; true
