#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; . $P/warm10.sh
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; /tmp/use-sound BlackHole; clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/gaps10 $P/gaps10.c 2>&1 | grep -A3 error; swiftc -o /tmp/usage $P/usage.swift 2>&1 | grep error
python3 -c "
import math, struct, wave
with wave.open('site/short.wav', 'wb') as w: w.setparams((1, 2, 48000, 0, 'NONE', '')); w.writeframes(b''.join(struct.pack('<h', int(9000 * math.sin(2 * math.pi * i / 80))) for i in range(96000)))"
cat > site/rest11.html <<'PAGE'
<!doctype html><title>Ready</title><button style="position: fixed; inset: 0; width: 100%; height: 100%">Go</button><script>const scene = location.search.slice(1), b = document.querySelector('button')
b.onclick = async () => { b.remove(); document.title = scene + ' began'
  if (scene === 'played') { window.c = new AudioContext(); const o = c.createOscillator(); o.connect(c.destination); o.start(); o.stop(c.currentTime + 2) }
  if (scene === 'silent') { window.c = new AudioContext(); await c.resume(); document.title = 'silent, ' + c.state }
  if (scene === 'paused') { window.a = new Audio('warm.wav'); await a.play(); setTimeout(() => { a.pause(); document.title = 'paused at ' + a.currentTime.toFixed(1) }, 3000) }
  if (scene === 'ended') { window.a = new Audio('short.wav'); a.onended = () => document.title = 'ended at ' + a.currentTime.toFixed(1); await a.play() } }</script>
PAGE
warmed=
for scene in ${SCENES:-quiet played silent paused ended}; do for w in ${WHO:-old trial chrome safari}; do U=http://127.0.0.1:8765/rest11.html?$scene
  case $w in chrome) names=('Google Chrome'); US='process "Google Chrome"'; rm -rf /tmp/c-rest; ("$C" --user-data-dir=/tmp/c-rest --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) names=(Safari WebKit); US='process "Safari"'; open -a Safari "$U"; sleep 8;;
    *) [ -f /tmp/$w.zip ] || continue; names=(hemo); US='(first process whose name is "hemo" and background only is false)'; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; [[ $warmed = *$w* ]] || { warm; warmed+=" $w"; }; open -a $A "$U"; sleep 6;; esac
  events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {900, 620}" > /dev/null; events "set frontmost of $US to true" > /dev/null; sleep 0.5; read -r x y w1 h1 <<< "$(place)"; hands click $((x + w1 / 2)) $((y + h1 * 2 / 3)) wait 500 move 1 760; { [ $w != chrome ] && [ $w != safari ] || allow > /dev/null 2>&1; } &
  sleep ${WARM:-25}; echo "--- $scene, $w: $(events "get name of window 1 of $US" | cut -c1-40)"; /tmp/usage ${MEASURE:-15} "${names[@]}" coreaudiod 2>&1 | grep -v '^      hemo' | cut -c1-200
  echo "    keeps the Mac awake: $(pmset -g assertions | grep -i 'audio\|hemo\|chrome\|safari\|webkit' | grep -v -i 'caffeinate' | sed 's/^ *//' | cut -c1-170 | tr '\n' ';')"
  case $w in chrome) pkill -f 'Google Chrome'; sleep 1.5; rm -rf /tmp/c-rest;; safari) pkill -x Safari; sleep 1.5;; *) hands key 12 cmd wait 1200; pkill -x hemo; sleep 1;; esac; done; done
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
