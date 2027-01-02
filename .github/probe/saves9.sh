#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; D=~/Downloads
echo '<!doctype html><meta charset=utf-8><title>The bill</title><h1>Three cups of tea</h1><p>Nine crowns, tea and cake.</p><p>And more tea.</p><textarea id=t rows=4 cols=40>tea one, tea two, tea three</textarea><p>tea below</p>' > site/bill.html
on() { /tmp/things tree 60 > /tmp/tree.txt; read -r x y w h <<< "$(grep -F "$1" /tmp/tree.txt | tail -1 | sed 's/.* at \([0-9-]*\),\([0-9-]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/')"; [ -n "$h" ] && hands click $((x + w / 2)) $((y + h / 2)) wait ${2:-800} || echo "  nothing is called $1"; }
new() { sleep ${2:-2}; echo "  $1: $(find $D ~/Pictures ~/Desktop ~/Documents -newer /tmp/then -type f 2> /dev/null | grep -v DS_Store | sed "s|$HOME|~|" | while read -r f; do echo "$f ($(file -b "${f/#\~/$HOME}" | cut -c1-40))"; done | tr '\n' ';')"; touch /tmp/then; sleep 1; }
wins() { events "get name of every window of $US" | sed 's/ — Hemoglobin//g' | cut -c1-200; }; mkdir -p $D
for which in ${WHO:-trial old}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m $D/*; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U/bill.html; sleep 7; echo "=== $which"
  events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; touch /tmp/then; sleep 1.2
  hands key 1 cmd alt wait 2500; new 'Command+Option+S'; shot "$which-picture"
  hands key 35 cmd wait 3500; on 'Save as PDF' 2500; new 'Save as PDF'; shot "$which-pdf"; hands key 53 wait 500
  hands key 43 cmd wait 1500 key 3 cmd wait 600 type 'where to save' wait 900; on 'Ask where to save each file' 700; shot "$which-setting"; hands key 13 cmd wait 1200; echo "  in front: $(wins)"
  hands key 1 cmd alt wait 3000; shot "$which-asks-picture"; echo "  a picture, asked: windows $(wins)"; hands key 36 wait 2500; new 'Return in the panel'; shot "$which-asked-picture"
  hands key 35 cmd wait 3500; on 'Save as PDF' 3000; shot "$which-asks-pdf"; hands key 0 cmd wait 200 type mine wait 300 key 36 wait 2500; new 'the PDF called mine'; shot "$which-asked-pdf"; hands key 53 wait 400 key 53 wait 400
  on 'text area' 300; hands key 126 cmd wait 300 key 124 wait 100 key 124 wait 100 key 124 wait 300 key 3 cmd wait 500 type tea wait 900; shot "$which-find"; echo "  Command+F in the text behind “tea”: $(/tmp/things tree 60 | grep -i ' of [0-9]' | head -2 | tr '\n' ' ' | cut -c1-160)"; hands key 53 wait 400
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; rm -rf /tmp/m "$H"; true
