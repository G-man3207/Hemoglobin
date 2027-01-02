#!/bin/bash
mkdir -p out; sw_vers | tail -2; clang -O1 -fobjc-arc -framework Cocoa -framework CoreText -Wno-deprecated-declarations -o /tmp/glyphs10 .github/probe/glyphs10.m 2>&1 | grep -A3 error; /tmp/glyphs10 out/glyphs.txt; wc -l out/glyphs.txt; head -c 1500 out/glyphs.txt; grep -a '^U+2200 ' out/glyphs.txt | cut -c1-900
