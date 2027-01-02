#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/walk $P/walk.swift 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/second.html
echo '--- on top'; /tmp/walk children
for state in 'at the side' away 'at the side again' 'away again'; do echo "--- $state"; hands key 1 cmd shift; for s in 0.1 0.4 0.8 1.5 3; do sleep $s; echo " $s s later:"; /tmp/walk children; done; events "get {role, name} of every UI element of window 1 of $US" | cut -c1-300; shot "$(tr ' ' '-' <<< $state)"; done
echo '--- the mouse at the left edge'; hands move $(at 400 300) wait 300 move $(at 100 300) wait 100 move $(at 2 300) wait 1200; /tmp/walk children; hands move $(at 600 400) wait 1500; /tmp/walk children; hands key 1 cmd shift wait 1000
echo '--- A long article'; go https://en.wikipedia.org/wiki/Tea 9000; /tmp/walk children; /tmp/things tree 60 > /tmp/tree.txt; wc -l < /tmp/tree.txt; tail -1 /tmp/tree.txt; grep -c AXHeading /tmp/tree.txt; echo ' headings'; /tmp/walk AXHeadingSearchKey 40; echo ' everything, one after the other'; /tmp/walk AXAnyTypeSearchKey 160 | cut -c1-200; cp /tmp/tree.txt out/tree.txt; shot 'article'
top -l 2 -s 3 -stats pid,cpu,mem,command | grep hemo | tail -n $(pgrep hemo | wc -l); hands key 12 cmd wait 2500; rm -rf out/Hemoglobin.app; true
