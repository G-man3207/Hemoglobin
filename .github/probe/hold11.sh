#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765
. $P/warm10.sh
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/gaps10 $P/gaps10.c 2>&1 | grep -A3 error; clang -O2 -o /tmp/hold11 $P/hold11.c 2>&1 | grep -A3 error; echo "  $(/tmp/hold11 cost)"; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"
python3 - <<'PY'
import math, struct, wave
one = b''.join(struct.pack('<h', int(12000 * math.sin(2 * math.pi * i / 80))) for i in range(80))
with wave.open('site/even.wav', 'wb') as w: w.setparams((1, 2, 48000, 0, 'NONE', '')); w.writeframes(one * (600 * 400))
PY
cat > site/even.html <<'PAGE'
<!doctype html><title>Even</title><audio id=a src=even.wav></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%">Play</button>
<script>let c; document.querySelector('button').onclick = () => { if (location.search !== '?script') return a.play(); if (c) return; c = new AudioContext(); const o = c.createOscillator(), g = c.createGain(); o.frequency.value = 600; g.gain.value = 0.366; o.connect(g).connect(c.destination); o.start() }
setInterval(() => { const t = c ? c.currentTime : a.currentTime; document.title = `Even ${(c ? c.state !== 'running' : a.paused) ? 'stands' : 'plays'} at ${t.toFixed(1)}` }, 200)</script>
PAGE
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.get-task-allow</key><true/><key>com.apple.security.device.audio-input</key><true/></dict></plist>' > /tmp/rights.plist; codesign --force --sign - --entitlements /tmp/rights.plist $A 2>&1 | grep -v replacing; warm; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"; for how in ${TONES:-file}; do open -a $A "$U/even.html?$how"; sleep 6; events "set frontmost of $US to true" > /dev/null; read -r x y wide high <<< "$(place)"; hands click $((x + wide / 2)) $((y + high * 2 / 3)) wait 2500; echo "  the tone comes from a $how"
  for which in ${WHICH:-browser}; do pid=$([ $which = page ] && pgrep -f -- '--page' | xargs ps -o pid=,rss= -p | sort -k2 -n | tail -1 | awk '{ print $1 }' || ps -axo pid=,command= | grep '[h]emo' | grep -v -- ' --\|grep\|bash\|python' | awk '{ print $1 }' | head -1)
    for ms in ${HOLDS:-0 20 40 60 70 80 90 100 130 200}; do sudo /tmp/hold11 $pid $ms 10 > /tmp/held.txt & perl=$!; /tmp/gaps10 BlackHole 9.5 600 > /tmp/heard.txt 2>&1; wait $perl; echo "    the $which ($pid) its main thread away for $ms ms each second: $(cat /tmp/held.txt)$(cat /tmp/heard.txt) | $(events "get name of window 1 of $US" | cut -c1-24)"; done; done; hands key 13 cmd wait 1000; done
  sudo sample $pid 1 1 -file /tmp/sample.txt > /dev/null 2>&1; echo "      its threads: $(grep -E '^ +[0-9]+ Thread_' /tmp/sample.txt | sed -E 's/^ +[0-9]+ Thread_[0-9a-f]+:? *//; s/DispatchQueue_[0-9]+: //' | sort | uniq -c | tr -s ' ' | tr '\n' ';' | cut -c1-400)"
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/m "$H" site/even.wav; true
