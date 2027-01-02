#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
sed -n "/^python3 -c '/,/^PAGE$/p; /^go() /p; /^press() /p; /^yes() /p; /^use() /p" $P/sound.sh > /tmp/parts.sh; . /tmp/parts.sh
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch 2>&1 | tail -1; sudo killall coreaudiod; sleep 4; }
n=0; for who in ${ORDER:-trial old afplay}; do n=$((n + 1)); app=$([ $who = afplay ] && echo trial || echo $who); use BlackHole > /dev/null; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$app.zip /tmp/m; tccutil reset Microphone io.hemoglobin.hemo > /dev/null 2>&1
  open -a $A; sleep 5; go http://127.0.0.1:8765/hum.html; press Hear 1 > /dev/null; press Allow 1 > /dev/null; yes; echo "=== pass $n: $who, listened to by $($A/Contents/MacOS/hemo --version)"
  player=; if [ $who = afplay ]; then (while :; do afplay site/hum.wav; done) & player=$!; else press Play 1 > /dev/null; fi; sleep 4; title "  before"
  c=$(pgrep -x coreaudiod); sudo kill -STOP $c; sleep 12; sudo kill -CONT $c; for i in 1 2 3 4 5 6 7 8; do sleep 2.6; title "  $((i * 3)) s after it"; done
  [ -n "$player" ] && { kill $player; pkill afplay; }; echo "  the sound server is $([ "$(pgrep -x coreaudiod)" = "$c" ] && echo 'the same one' || echo 'another one by now')"; hands key 12 cmd wait 2000; pkill -x hemo; sleep 1; done
use Apple > /dev/null; rm -rf /tmp/m "$H"; true
