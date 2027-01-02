#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -fobjc-arc -framework Cocoa -framework QuartzCore -Wno-deprecated-declarations -o /tmp/turn10 $P/turn10.m 2>&1 | grep -A3 error
for gap in 0 0.1 0.3 0.6 0.9 1.2 1.6 2.2; do echo "  $gap s after each other"; /tmp/turn10 $gap; sleep 2; done
