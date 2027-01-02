#!/bin/bash
sw_vers | tail -2; clang -O1 -fobjc-arc -framework Cocoa -framework CoreText -Wno-deprecated-declarations -o /tmp/faces10 .github/probe/faces10.m 2>&1 | grep -A3 error; /tmp/faces10 2> /dev/null
