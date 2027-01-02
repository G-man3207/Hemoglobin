#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; clang -framework AudioToolbox -framework CoreAudio -framework CoreFoundation -o /tmp/tone $P/tone.c 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
few() { perl -e 'alarm shift; exec @ARGV' "$@" 2>/dev/null; }
asked() { events 'tell process "UserNotificationCenter" to get value of static text 1 of window 1' | grep -v 'rror' | cut -c1-120; }
no() { events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name starts with "Don")' > /dev/null; sleep 1; }
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.device.audio-input</key><true/></dict></plist>' > /tmp/ears.plist; n=0
for right in with without; do for mode in ${MODES:-unit hal queue}; do n=$((n + 1)); A=/tmp/tones/Tone$n.app; mkdir -p $A/Contents/MacOS; cp /tmp/tone $A/Contents/MacOS/tone
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.hemoglobin.tone%s</string><key>CFBundleName</key><string>Tone %s</string><key>CFBundleExecutable</key><string>tone</string><key>CFBundlePackageType</key><string>APPL</string><key>NSMicrophoneUsageDescription</key><string>Only a try.</string></dict></plist>' $n $n > $A/Contents/Info.plist
  codesign --force --sign - --options runtime $([ $right = with ] && echo --entitlements /tmp/ears.plist) $A 2> /dev/null; rm -f /tmp/tone.said; few 8 open -n $A --args $mode; sleep 4
  a=$(asked); echo "  $mode, $right the right to hear: [$a] heard $(few 6 /tmp/hear BlackHole 1 | cut -c1-44), it says $(cat /tmp/tone.said 2>/dev/null)"; [ -n "$a" ] && no; pkill -9 -x tone; sleep 1; done; done
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/tones; true
