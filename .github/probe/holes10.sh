#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; Q=${WAY:-light}
. $P/warm10.sh
which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; [ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
for c in gaps10 use-sound; do clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/$c $P/$c.c 2>&1 | grep -A3 error; done; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"
mkdir -p site/films; cp $P/large10.html $P/ping10.html site/; ffmpeg -v error -f lavfi -i testsrc2=size=640x480:rate=30 -t 90 -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv -y -c:v libx264 -profile:v main -level 3.0 -preset veryfast -b:v 1M -g 150 -movflags frag_keyframe+empty_moov+default_base_moof site/films/small.mp4
ffmpeg -v error -f lavfi -i sine=frequency=600:sample_rate=48000 -af volume=10dB -ac 2 -t 90 -y -c:a libopus -b:a 128k -f webm site/films/tone.weba
sed -n "/^cat > \/tmp\/ping.py/,/^PY$/p" $P/large10.sh > /tmp/make-ping.sh; . /tmp/make-ping.sh; python3 /tmp/ping.py > /dev/null 2>&1 & pings=$!
yes() { [[ $w == chrome || $w == safari ]] && return; local i; for i in 1 2 3 4 5 6 7 8; do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' | grep -q '^button' && { sleep 1.5; return; }; sleep 0.3; done; }
/tmp/screen2 ${SCREEN:-2560 1440} 1 0 0 main & screen=$!; sleep 7; : > /tmp/all.txt
for w in ${WHO:-old trial}; do case $w in chrome|safari) ;; *) rm -rf /tmp/h-$w /tmp/m; mkdir /tmp/h-$w /tmp/m; ditto -xk /tmp/$w.zip /tmp/h-$w; ditto -xk /tmp/$w.zip /tmp/m; echo "  $w is $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"; warm;; esac; done
for r in $(seq ${ROUNDS:-6}); do for w in ${WHO:-old trial}; do rm -rf /tmp/m "$H"
  case $w in safari) W1='process "Safari"'; open -a Safari "$U/large10.html?$Q"; sleep 5;; chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-la; ("$C" --user-data-dir=/tmp/c-la --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/large10.html?$Q" > /dev/null 2>&1 < /dev/null) & sleep 7;;
    *) W1=$US; open -a /tmp/h-$w/Hemoglobin.app "$U/large10.html?$Q"; sleep 5;; esac
  events "set position of window 1 of $W1 to {0, 26}" > /dev/null; events "set size of window 1 of $W1 to {1980, 1330}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1; hands click 700 700 wait 600; yes; hands key 45 cmd wait 1500 key 37 cmd wait 400 type '127.0.0.1:8767/' key 36 wait 1200
  events "set position of window 1 of $W1 to {2000, 40}" > /dev/null; events "set size of window 1 of $W1 to {540, 400}" > /dev/null; sleep 3; s=$(/tmp/gaps10 BlackHole 20 600 2>&1); echo "    round $r, $w: $s"; echo "$w|$s" >> /tmp/all.txt; echo "        $(events "get name of every window of $W1" | tr ',' '\n' | grep -E 'Ping|over|100 ms' | tr '\n' ',' | cut -c1-170)"
  case $w in safari) pkill -x Safari; sleep 1;; chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done; done
python3 -I - <<'PY'
import re
all = {}
for l in open('/tmp/all.txt'):
    w, s = l.split('|', 1); m = re.search(r'silent (\d+) times, (\d+) ms in all, (\d+) at the most; (\d+) jumps', s); d = all.setdefault(w, [0, 0, 0, 0, 0, 0])
    if not m or 'MISSED' in s: d[5] += 1; continue
    d[0] += 1; d[1] += int(m[1]); d[2] += int(m[2]); d[3] = max(d[3], int(m[3])); d[4] += int(m[4])
for w, d in all.items(): print(f'  {w}: {d[0]} rounds of 20 s: {d[1]} holes, {d[2]} ms in all, {d[3]} at the most, {d[4]} jumps' + (f'; {d[5]} rounds left out, as the listener itself missed something' if d[5] else ''))
PY
kill $pings $screen 2> /dev/null; /tmp/use-sound Apple > /dev/null; rm -rf site/films /tmp/m /tmp/h-* "$H" /tmp/c-la; true
