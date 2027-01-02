#!/bin/bash
for s in families lines widths traks; do echo "=== $s"; mkdir -p out; bash .github/probe/$s.sh; mkdir -p kept/$s; mv out/* kept/$s/ 2>/dev/null; done; mkdir -p out; mv kept/* out/; for d in out/*/; do n=$(basename $d); for f in $d*; do mv $f out/$n-$(basename $f); done; done; true
