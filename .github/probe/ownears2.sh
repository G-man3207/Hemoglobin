#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; W=$HOME/own; rm -rf $W; mkdir -p $W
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
plist() { printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>%s</string><key>CFBundleName</key><string>%s</string><key>CFBundleExecutable</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string>%s</dict></plist>' "$1" "$2" "$3" "$4"; }
WHY='<key>NSMicrophoneUsageDescription</key><string>It goes to websites that you let use your microphone, and to no others.</string>'; n=0
sign() { codesign --force --sign - --options runtime "$@" 2>&1 | grep -v replacing; }
over() { pkill -9 -x ears; pkill -9 -x calls; pkill afplay; sleep 1; }
out() { few 6 /tmp/hear BlackHole 1 | cut -c1-40; }
told() { cat $EARS_SAY 2>/dev/null | awk 'NR == 1 { t = $1 } { $1 = "      +" ($1 - t) " ms"; print }' | cut -c1-150 | head -${1:-9}; }
judge() { log show --start "$1" --style compact --predicate 'process == "tccd" AND subsystem == "com.apple.TCC"' 2>/dev/null | grep -i 'microphone\|audio-input\|AUTHREQ_RESULT\|AUTHREQ_PROMPT\|hemoglobin.try' | sed -E 's/^([^ ]+ [^ ]+) +[A-Za-z]+ +tccd\[[^]]*\] //; s/com.apple.TCC:access//' | cut -c1-900 | awk '!seen[substr($0, 25)]++' | head -${2:-16} | sed 's/^/        /'; }
for how in ${HOWS:-hidden-alone plain-alone plain-opens same-alone both-alone today-alone}; do kind=${how%-*} way=${how#*-}; n=$((n + 1)); echo "  $how"; A=$W/Outer$n.app; mkdir -p $A/Contents/MacOS; cp /tmp/ears $A/Contents/MacOS/ears; export EARS_SAY=$W/said$n; id=io.hemoglobin.try.outer$n
  if [ $kind = today ]; then plist $id "Outer $n" ears "$WHY" > $A/Contents/Info.plist; IN=Contents/MacOS/ears; sign --entitlements /tmp/right.plist $A
  else B=$A/Contents/Helpers/Calls.app; mkdir -p $B/Contents/MacOS; cp /tmp/ears $B/Contents/MacOS/calls; plist $id "Outer $n" ears > $A/Contents/Info.plist; IN=Contents/Helpers/Calls.app/Contents/MacOS/calls
    plist $([ $kind = same ] && echo $id || echo $id.calls) "Outer $n for calls" calls "$WHY$([ $kind = hidden ] && echo '<key>LSUIElement</key><true/>')" > $B/Contents/Info.plist; sign --entitlements /tmp/right.plist $B; sign $([ $kind = both ] && echo --entitlements /tmp/right.plist) $A; echo "    the inner one's rights: $(codesign -d --entitlements - --xml $B 2>/dev/null | grep -o 'audio-input' | head -1), the outer one's: $(codesign -d --entitlements - --xml $A 2>/dev/null | grep -o 'audio-input' | head -1)"; fi
  codesign --verify --deep --strict $A && echo "    the signature is whole" || echo '    THE SIGNATURE IS BROKEN'
  few 8 open -n $A --env EARS_SAY=$EARS_SAY --args plays 10; sleep 3; q=$(asked); echo "    THE APP PLAYS: asked [$q], outside $(out)"; [ -n "$q" ] && press Don; over; rm -f $EARS_SAY
  (few 40 afplay /tmp/hum.wav &); sleep 1; from=$(date '+%Y-%m-%d %H:%M:%S'); t=$IN; [ $way = opens ] && t=${IN%/Contents/MacOS/*}; few 8 open -n $A --env EARS_SAY=$EARS_SAY --args $way $t hears 6; sleep 4; q=$(asked); echo "    THE INNER ONE LISTENS: asked [$q]"; shot "$how-asks"; [ -n "$q" ] && { press Allow; sleep 3.5; }; told 12; judge "$from"; over; done
/tmp/use-sound Apple > /dev/null; rm -rf $W; true
