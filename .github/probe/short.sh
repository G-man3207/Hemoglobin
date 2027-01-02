#!/bin/bash
clang -fobjc-arc -framework Foundation -o /tmp/short .github/probe/short.m || exit 1
sysctl hw.memsize vm.swapusage kern.memorystatus_vm_pressure_level kern.memorystatus_level
echo '--- pretended'
/tmp/short 22 > /tmp/short.txt & P=$!
sleep 3; for l in warn critical normal; do echo "$l at $(date +%S)"; (sudo -n memory_pressure -S -l $l 2>&1 & W=$!; sleep 5; sudo -n kill $W 2>/dev/null) | tail -2; done
wait $P; cat /tmp/short.txt
echo '--- in earnest'
/tmp/short 75 > /tmp/short.txt & P=$!
sleep 2; (perl -e 'alarm 60; exec @ARGV' memory_pressure -l warn 2>&1 | grep -v '^$' | tail -4)
wait $P; cat /tmp/short.txt
sysctl vm.swapusage kern.memorystatus_vm_pressure_level kern.memorystatus_level
