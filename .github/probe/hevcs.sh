#!/bin/bash
. .github/mac-tools.sh; set +u
P=$PWD/.github/probe; swiftc -O -o /tmp/costs $P/costs.swift 2>&1 | grep error; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; mkdir -p site/films; cp $P/chips.html $P/hevc.html site/; python3 $P/count.py hevc
ffmpeg -v error -nostdin -y -display_rotation 90 -i site/films/count-hevc.mp4 -t 3 -c copy -tag:v hvc1 site/films/side.mp4; ffmpeg -v error -nostdin -y -i site/films/count-hevc.mp4 -t 6 -c copy -tag:v hvc1 -movflags frag_keyframe+empty_moov+default_base_moof site/films/pieces.mp4; ls -l site/films
now() { sleep ${2:-1.6}; echo "  $1: $(events "get name of (first window of $US whose name contains \"Chips\")" | sed 's/ — Hemoglobin//')"; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-2500}; }
chip() { echo "  $1: $(pgrep -f -- '--films' | wc -l | tr -d ' ') process for the chip, $(ps -o time= -p $(pgrep -f -- '--films' | head -1) 2>/dev/null) of the processor, $(for q in $(pgrep -f -- '--films'); do sudo footprint -p $q 2>/dev/null | sed -n 's/.*phys_footprint: *//p' | head -1; done | tr '\n' ' ') each"; }
rm -rf "$HOME/Library/Application Support/hemo"; make_app; A=$PWD/out/Hemoglobin.app; open --stderr $PWD/out/said-hevc.txt $A; sleep 5; events "set position of window 1 of $US to {20, 40}" > /dev/null; events "set size of window 1 of $US to {960, 660}" > /dev/null; sleep 1
echo '--- one after the other, by a script'; go "http://127.0.0.1:8765/hevc.html" 45000; shot 'answers'; $A/Contents/MacOS/hemo --session h --once open "http://127.0.0.1:8765/hevc.html" then wait 500 then eval "document.title" 2>&1 | tail -1
for f in count-hevc.mp4 count-hevc10.mp4; do echo "--- $f"; go "http://127.0.0.1:8765/chips.html?$f" 4000; now 'after 4 seconds'; chip 'then'; sleep 4; now 'after 10'; shot "$f"; sudo /tmp/costs 6
  hands key 35 wait 1500; now 'stands' 0.3; shot "$f-stands"; hands key 35 wait 2500; now 'goes on'; hands key 1 wait 4000; now 'small'; shot "$f-small"; hands key 1 wait 4000; now 'large again'
  hands key 31 wait 300; now 'something mixes with it' 0.3; shot "$f-mixed"; sleep 5; now 'five seconds later' 0.3; chip 'then'; hands key 31 wait 4000; now 'and no more'
  hands key 3 cmd ctrl wait 4000; now 'on the whole screen'; shot "$f-whole"; hands key 3 cmd ctrl wait 4000; now 'and back'; chip 'then'; done
echo '--- back to the page before, which slept'; hands key 33 cmd wait 5000; now 'back'; chip 'then'; hands key 30 cmd wait 5000; now 'and forward'; chip 'then'
echo '--- jumps'; go "http://127.0.0.1:8765/chips.html?jumps=count-hevc.mp4" 20000; now 'twenty seconds of them'
echo '--- another tab, and back'; hands key 17 cmd wait 3000; hands key 48 ctrl wait 3000; now 'back'; chip 'then'
echo '--- the process ends in the middle of it'; go "http://127.0.0.1:8765/chips.html?count-hevc.mp4" 6000; now 'before'; pkill -9 -f -- '--films'; now 'right after' 1; now 'three seconds later' 3; hands key 15 cmd wait 4000; now 'loaded again'; chip 'then'
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; head -20 out/said-hevc.txt; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; log show --last 8m --style compact --predicate 'eventMessage CONTAINS "deny" AND eventMessage CONTAINS "hemo("' 2>/dev/null | sed 's/.*hemo([0-9]*) //' | sort | uniq -c | sort -rn | head -8 | cut -c1-200
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; ("$C" --user-data-dir=/tmp/c --no-first-run --no-default-browser-check --window-size=960,700 --autoplay-policy=no-user-gesture-required "http://127.0.0.1:8765/hevc.html" > /dev/null 2>&1 < /dev/null) & sleep 50; screencapture -x -t png out/chrome-answers.png; pkill -f 'Google Chrome'
rm -rf out/Hemoglobin.app site/films; true
