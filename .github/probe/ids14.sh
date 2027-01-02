#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -Wno-deprecated-declarations -Wno-undeclared-selector -framework Cocoa -framework ApplicationServices -o /tmp/ids14 $P/ids14.m 2>&1 | grep error; swiftc -o /tmp/heard $P/heard.swift 2>&1 | grep error; printf '%s\n' AXFocusedUIElementChanged AXUIElementDestroyed > /tmp/names
for listens in 0 1; do for mend in 0 1; do echo "=== mend $mend, asked for $([ $listens = 0 ] && echo one thing || echo four at once), on $(sw_vers -productVersion)"; (/tmp/ids14 app $mend > out/app-$listens-$mend.txt 2>&1) & sleep 3; pid=$(pgrep -f "ids14 app" | head -1); events "set frontmost of (first process whose unix id is $pid) to true" > /dev/null; ear=; false && { (/tmp/heard $pid 60 true > out/heard-$mend.txt 2>&1) & ear=$!; sleep 1; }
  /tmp/ids14 $pid $listens | tail -6 | cut -c1-200; sort out/app-$listens-$mend.txt | sed 's/turn [0-9]*: //; s/after [0-9]*/after some/' | sort | uniq -c; kill $pid $ear; sleep 1; done; done; true
