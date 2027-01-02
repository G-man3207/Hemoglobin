#!/bin/bash
. /dev/stdin <<< "$(sed -n '4,/^use()/p' .github/probe/sound.sh)"
make_app; tccutil reset Microphone io.hemoglobin.hemo > /dev/null
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch 2>&1 | tail -1; sudo killall coreaudiod; sleep 4; }
use BlackHole; open --stderr $PWD/out/said.txt out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/hum.html; press Hear 1; press Allow 1; yes; press Play 4; title 'it plays'
pmset -g | head -30; date +%T; sudo pmset relative wake 20; sudo pmset sleepnow
for i in $(seq 12); do sleep 5; echo "$(date +%T) $(title "$((i * 5)) s after")"; done
pmset -g log | grep -E ' (Sleep|Wake|DarkWake) ' | tail -6 | cut -c1-200; cat out/said.txt | head
rm -r out/Hemoglobin.app
