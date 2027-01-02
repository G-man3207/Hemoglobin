#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; swiftc -O -o /tmp/reach9 $P/reach9.swift 2>&1 | grep error
python3 - <<'PY'
kinds = ['<a href=y>Link {n}</a>', '<button>Button {n}</button>', '<label>Field {n} <input value=ab></label>', '<label><input type=checkbox> Box {n}</label>', '<details><summary>More {n}</summary>x</details>', '<label>Kind {n} <select><option>Red<option>Blue</select></label>']
for i in range(24):
    k = kinds[i % 6].replace('{n}', str(i)); more = ''.join(f'<p>Line {j} of page {i} has some words.</p>' for j in range(3 + i % 5 * 8))
    open(f'site/l{i}.html', 'w').write(f'<!doctype html><html lang=en><meta charset=utf-8><title>page {i}</title><style>body {{ font: 18px sans-serif; padding: 60px 30px }}</style><p>Words of page {i}.</p><p>{k}</p>{more}')
PY
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; : > /tmp/hemo-asked; (/tmp/m/Hemoglobin.app/Contents/MacOS/hemo "$U/l0.html" > /dev/null 2>&1 < /dev/null) & sleep 7
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; events "set frontmost of $US to true" > /dev/null; sleep 1; pid=$(events "get unix id of $US"); (/tmp/reach9 $pid 4000 > "out/$which.reach" 2>&1) & sleep 2
  for r in $(seq ${ROUNDS:-150}); do i=$((r * 5 % 24)); hands key 37 cmd wait 250 type "127.0.0.1:8765/l$i.html" key 36 wait 1500 click 700 620 wait 150 key 48 wait 250; done
  pkill -TERM -x reach9; sleep 1; echo "=== $which"; tail -1 "out/$which.reach"; grep -v "ways up" "out/$which.reach" | cut -c1-330 | head -${LINES_:-40}; cp /tmp/hemo-asked "out/$which.asked"; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; rm -rf /tmp/m "$H"; true
