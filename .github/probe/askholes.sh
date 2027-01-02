#!/bin/bash
echo "=== holes"; sw_vers | tail -2; sysctl -n machdep.cpu.brand_string hw.ncpu | tr '\n' ' '; echo; cc -O2 -w -o /tmp/holes .github/probe/holes.c && /tmp/holes && /tmp/holes; echo "=== holes ended: 0"; mkdir -p out; date > out/date.txt
