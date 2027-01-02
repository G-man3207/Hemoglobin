#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; U=http://127.0.0.1:8765
. $P/warm10.sh
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -O2 -framework CoreAudio -framework CoreFoundation -o /tmp/gaps10 $P/gaps10.c 2>&1 | grep -A3 error; echo "  the sound goes to: $(/tmp/use-sound BlackHole | tail -1)"
python3 - <<'PY'
import math, struct, wave
one = b''.join(struct.pack('<h', int(12000 * math.sin(2 * math.pi * i / 80))) for i in range(80))
with wave.open('site/even.wav', 'wb') as w: w.setparams((1, 2, 48000, 0, 'NONE', '')); w.writeframes(one * (600 * 400))
PY
echo '<!doctype html><title>Even</title><audio id=a src=even.wav></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%" onclick="a.play()">Play</button><script>setInterval(() => { document.title = `Even ${a.paused ? "stands" : "plays"} at ${a.currentTime.toFixed(1)}` }, 200)</script>' > site/even.html
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; warm; echo "=== $w, $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion)"; open -a $A $U/even.html; sleep 6; events "set frontmost of $US to true" > /dev/null; read -r x y wide high <<< "$(place)"; hands click $((x + wide / 2)) $((y + high * 2 / 3)) wait 2500
  for which in ${WHICH:-browser page}; do pid=$([ $which = page ] && pgrep -f -- '--page' | xargs ps -o pid=,rss= -p | sort -k2 -n | tail -1 | awk '{ print $1 }' || ps -axo pid=,command= | grep '[h]emo' | grep -v -- ' --\|grep\|bash\|python' | awk '{ print $1 }' | head -1)
    for ms in ${HOLDS:-0 20 40 50 60 80 100 150 300}; do perl -MTime::HiRes=usleep -e 'my ($p, $ms) = @ARGV; for (1 .. 10) { if ($ms) { kill STOP => $p; usleep($ms * 1000); kill CONT => $p } usleep(1000000 - $ms * 1000) }' $pid $ms & perl=$!; /tmp/gaps10 BlackHole 9.5 600 > /tmp/heard.txt 2>&1; wait $perl; echo "    the $which ($pid) away for $ms ms each second: $(cat /tmp/heard.txt) | $(events "get name of window 1 of $US" | cut -c1-24)"; done; done
  hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/m "$H" site/even.wav; true
