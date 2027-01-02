#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
cp $P/evens.html site/; cc -O2 -fobjc-arc -framework Cocoa -framework ScreenCaptureKit -framework CoreMedia -framework CoreVideo -o /tmp/xrows $P/xrows.m 2>&1 | grep error; sysctl -n hw.ncpu; make_app; rm -rf "$HOME/Library/Application Support/hemo"
defaults write com.apple.universalaccess reduceMotion -bool false; killall cfprefsd 2> /dev/null; sleep 1; open $PWD/out/Hemoglobin.app; sleep 5; W="window 1 of $US"; events "set position of $W to {25, 40}" > /dev/null; events "set size of $W to {973, 640}" > /dev/null; sleep 1
u=0; while read -r how <&3; do u=$((u + 1)); hands key 37 cmd wait 400 type "http://127.0.0.1:8765/evens.html?$((100 + u))" key 36 wait 2500; read -r x y w h <<< "$(place)"
  : > /tmp/hemo-beats.txt; /tmp/xrows /tmp/rows.bin $x $((y + 150)) $((h - 175)) 32 5 $how 2>&1 | grep -v "pictures$"; sleep 0.3; mv /tmp/hemo-beats.txt "out/beats-$u.txt"; top -l 2 -n 6 -o cpu -stats command,cpu | tail -6 | tr '\n' ';'; echo; python3 $P/evens.py /tmp/rows.bin $((h - 175)) "$how" $([[ $how = steady* ]] && echo fingers)
  python3 $P/beats.py "out/beats-$u.txt"
done 3<<< "$(printf 'steady 10 8.333\nwheel 3 100')"
: > /tmp/hemo-beats.txt; hands key 37 cmd wait 400 type "http://127.0.0.1:8765/evens.html?200" key 36 wait 2500; : > /tmp/hemo-beats.txt; for i in $(seq 25); do hands wheel 0 -5; done; mv /tmp/hemo-beats.txt out/beats-alone.txt; echo '--- while nobody takes pictures of the screen'; python3 $P/beats.py out/beats-alone.txt
hands key 12 cmd wait 1500; true
