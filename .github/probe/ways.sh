#!/bin/bash
mkdir -p out; sw_vers | tail -2; P=$PWD/.github/probe; clang -O2 -fobjc-arc -Wno-deprecated-declarations -framework Cocoa -framework QuartzCore -framework AVFoundation -framework CoreMedia -framework CoreVideo -framework IOSurface -o /tmp/ways $P/ways.m 2>&1 | grep error
/tmp/ways > out/said.txt 2>&1 & sleep 5; screencapture -x -D 1 out/ways.png; wait; head -60 out/said.txt | cut -c1-200; true
