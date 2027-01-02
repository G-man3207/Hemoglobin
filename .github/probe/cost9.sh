#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -O -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 -c "
n = ${PARTS:-4000}
open('site/cost.html', 'w').write('<!doctype html><meta charset=utf-8><title>Cost</title>' + ''.join(f'<p>Line {i} of many with <a href=y{i}>a link</a> in it.</p>' for i in range(n)))"
for r in 1 2; do for which in ${WHO:-trial old}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U/cost.html; sleep 9; echo "=== $which, round $r"
  for i in 1 2 3; do echo "  $i: $(/tmp/things tree 60 | tail -1 | cut -c1-120)"; done; hands key 15 cmd wait 4000; echo "  after Reload: $(/tmp/things tree 60 | tail -1 | cut -c1-120)"
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; done; rm -rf /tmp/m "$H"; true
