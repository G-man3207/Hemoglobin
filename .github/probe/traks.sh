#!/bin/bash
mkdir -p out; sw_vers | tail -2; chmod +x hemo; G='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; P=$PWD/.github/probe
swiftc -O -o /tmp/traks $P/traks.swift 2>&1 | grep error; /tmp/traks | tee out/coretext.txt
"$G" --headless=new --user-data-dir=/tmp/c-traks --virtual-time-budget=9000 --dump-dom "file://$P/px-traks.html" 2>/dev/null | sed 's/<\/pre>.*//; s/.*<pre[^>]*>//' | grep '|[0-9]' | tee out/chrome.txt
echo '--- ours'; ./hemo open "file://$P/px-traks.html" > /dev/null; sleep 2; ./hemo text | sed 's/^ready//' | grep '|[0-9]' | tee out/ours.txt; true
