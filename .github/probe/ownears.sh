#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; W=/tmp/own; rm -rf $W; mkdir -p $W
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; clang -fobjc-arc -framework AVFoundation -framework AppKit -framework CoreMedia -framework AudioToolbox -o /tmp/ears $P/ears.m 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
python3 -c '
import math, struct, wave
with wave.open("/tmp/hum.wav", "wb") as w:
    w.setparams((2, 2, 48000, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 48000))] * 2) for i in range(48000 * 40)))'
few() { perl -e 'alarm shift; exec @ARGV' "$@" 2>/dev/null; }
asked() { few 6 osascript -e 'tell application "System Events" to tell process "UserNotificationCenter" to get value of every static text of window 1' | cut -c1-200; }
press() { few 6 osascript -e "tell application \"System Events\" to tell process \"UserNotificationCenter\" to click (first button of window 1 whose name starts with \"$1\")" > /dev/null; sleep 1; }
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.device.audio-input</key><true/></dict></plist>' > /tmp/right.plist
plist() { printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>%s</string><key>CFBundleName</key><string>%s</string><key>CFBundleExecutable</key><string>ears</string><key>CFBundlePackageType</key><string>APPL</string>%s</dict></plist>' "$1" "$2" "$3"; }
WHY='<key>NSMicrophoneUsageDescription</key><string>It goes to websites that you let use your microphone, and to no others.</string>'; QUIET='<key>LSUIElement</key><true/>'; n=0
make() { n=$((n + 1)); A=$W/Outer$n.app; mkdir -p $A/Contents/MacOS; cp /tmp/ears $A/Contents/MacOS/ears; export EARS_SAY=$W/said$n
  if [ $1 = today ]; then plist io.hemoglobin.try.outer$n "Outer $n" "$WHY" > $A/Contents/Info.plist; IN=Contents/MacOS/ears; codesign --force --sign - --options runtime --entitlements /tmp/right.plist $A 2>&1 | grep -v 'replacing'
  else plist io.hemoglobin.try.outer$n "Outer $n" > $A/Contents/Info.plist; B=$A/Contents/${PLACE:-Helpers}/Calls.app; mkdir -p $B/Contents/MacOS; cp /tmp/ears $B/Contents/MacOS/ears; plist io.hemoglobin.try.outer$n.calls "${CALLED:-Outer $n for calls}" "$WHY$QUIET" > $B/Contents/Info.plist; IN=Contents/${PLACE:-Helpers}/Calls.app/Contents/MacOS/ears
    codesign --force --sign - --options runtime --entitlements /tmp/right.plist $B 2>&1 | grep -v replacing; codesign --force --sign - --options runtime $A 2>&1 | grep -v replacing; fi
  codesign --verify --deep --strict $A && echo "    the signature is whole" || echo '    THE SIGNATURE IS BROKEN'; }
run() { few 8 open -n $A --env EARS_SAY=$EARS_SAY --args "$@"; }
over() { pkill -9 -x ears; pkill afplay; sleep 1; }
out() { few 6 /tmp/hear BlackHole 1 | cut -c1-40; }
told() { cat $EARS_SAY 2>/dev/null | awk -v from="$1" 'NR == 1 { t = $1 } { $1 = "      +" ($1 - t) " ms"; print }' | cut -c1-150 | head -${2:-9}; }
for how in ${HOWS:-today-alone inner-alone inner-starts inner-opens}; do kind=${how%-*} way=${how#*-}; echo "  $how: the right is in $([ $kind = today ] && echo 'the app itself, as today' || echo 'a small app inside only'), which is started by: $way"
  make $kind; run plays 12; sleep 3; q=$(asked); echo "    THE APP PLAYS: asked [$q], outside $(out)"; [ -n "$q" ] && { press Don; echo "      after Don't Allow: outside $(out)"; }; over; tccutil reset Microphone > /dev/null 2>&1
  make $kind; (few 40 afplay /tmp/hum.wav &); sleep 1; t=$IN; [ $way = opens ] && t=${IN%/Contents/MacOS/ears}; run $way $t hears 6; sleep 4; q=$(asked); echo "    THE INNER ONE LISTENS: asked [$q]"; shot "$how-asks"; [ -n "$q" ] && { press Allow; sleep 3.5; }; told 0 12; ps -axo rss,command | grep '[e]ars hears' | awk '{ printf "      memory %.1f MB\n", $1 / 1024 }' | head -1; over
  rm -f $EARS_SAY; (few 20 afplay /tmp/hum.wav &); sleep 1; run $way $t hears 2; sleep 4; echo "    AND ONCE MORE: asked [$(asked)]"; told 0 7; over
  run plays 8; sleep 3; echo "    THE APP PLAYS AFTER THAT: asked [$(asked)], outside $(out)"; [ -n "$(asked)" ] && press Don; over
  echo "    in the list for microphones: $(sudo sqlite3 "$HOME/Library/Application Support/com.apple.TCC/TCC.db" "select client, auth_value from access where service = 'kTCCServiceMicrophone' and client like '%hemoglobin%'" 2>&1 | tr '\n' ' ')"; done
/tmp/use-sound Apple > /dev/null; rm -rf $W; true
