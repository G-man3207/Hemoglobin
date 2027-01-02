#!/bin/bash
P=.github/probe; sw_vers -productVersion; sysctl -n hw.ncpu machdep.cpu.brand_string; cc -O1 -o /tmp/qos $P/qos.c 2>&1 | grep -A3 error; /tmp/qos
for load in 0 8; do for i in $(seq $load); do yes > /dev/null & done; echo "--- load $load"; for round in 1 2; do for q in none interactive initiated utility; do /tmp/qos run $q 6; done; done; [ $load = 0 ] || killall yes; sleep 1; done; true
