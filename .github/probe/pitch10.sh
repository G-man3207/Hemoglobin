#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
. $P/warm10.sh
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
for c in gaps10 use-sound; do clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/$c $P/$c.c 2>&1 | grep -A3 error; done; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"
cat > site/pitch.html <<'PAGE'
<!doctype html><title>Pitch</title><button style="position: fixed; inset: 0; width: 100%; height: 100%">Play</button>
<script>let c; document.querySelector('button').onclick = () => { if (c) { c.close(); return c = null } c = new AudioContext(); const o = c.createOscillator(), g = c.createGain(); o.frequency.value = 600; g.gain.value = 0.366; o.connect(g).connect(c.destination); o.start() }</script>
PAGE
short() { sed -n 's/^silent \([0-9]*\) times, \([0-9]*\) ms.*most; \([0-9]*\) jumps.*worst twentieth \(-*[0-9]*\);.*the tone is at \([0-9.]*\) Hz\(.*\)/\5,\3c,\4dB,\2ms\6/p' <<< "$1" | sed 's/; THE LISTENER.*/(missed)/'; }
for w in ${WHO:-old chrome safari}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/pitch.html; sleep 6;; chrome) W1='process "Google Chrome"'; rm -rf /tmp/c-pi; ("$C" --user-data-dir=/tmp/c-pi --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/pitch.html > /dev/null 2>&1 < /dev/null) & sleep 8;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm; rm -rf "$H"; open -a $A $U/pitch.html; sleep 6;; esac
  echo "=== $w, macOS $(sw_vers -productVersion)"; events "set position of window 1 of $W1 to {0, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 0.8
  for round in 'the first sound' 'once more, 3 s after it ended'; do hands click 500 400; began=$(date +%s); said=; while [ $(($(date +%s) - began)) -lt ${SECONDS_ON:-70} ]; do t=$(($(date +%s) - began)); r=$(/tmp/gaps10 BlackHole 2 600 2>&1); said+=" ${t}s:$(short "$r")"; sleep ${REST:-3}; done
    echo "    $round:$said | the last: $r"; hands click 500 400 wait 3000; done
  case $w in safari) pkill -x Safari; sleep 1;; chrome) pkill -f 'Google Chrome'; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8;; esac; done
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/m "$H" /tmp/c-pi; true
