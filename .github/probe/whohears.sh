#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; clang -framework AudioToolbox -framework CoreAudio -framework CoreFoundation -o /tmp/tone $P/tone.c 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
python3 -c '
import math, struct, wave
with wave.open("/tmp/hum.wav", "wb") as w:
    w.setparams((2, 2, 48000, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 48000))] * 2) for i in range(48000 * 40)))'
few() { perl -e 'alarm shift; exec @ARGV' "$@" 2>/dev/null; }
asked() { few 6 osascript -e 'tell application "System Events" to tell process "UserNotificationCenter" to get value of static text 1 of window 1' | cut -c1-90; }
press() { few 6 osascript -e "tell application \"System Events\" to tell process \"UserNotificationCenter\" to click (first button of window 1 whose name starts with \"$1\")" > /dev/null; sleep 1.5; }
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.device.audio-input</key><true/></dict></plist>' > /tmp/ears.plist; n=0
app() { # MAIN HELPER, each with or without the right; the app is in $A
  n=$((n + 1)); A=/tmp/tones/Two$n.app; mkdir -p $A/Contents/MacOS; cp /tmp/tone $A/Contents/MacOS/tone; cp /tmp/tone $A/Contents/MacOS/helper; rm -f /tmp/tone.*[a-z]; cp /dev/null /tmp/tone.none
  printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>io.hemoglobin.two%s</string><key>CFBundleName</key><string>Two %s</string><key>CFBundleExecutable</key><string>tone</string><key>CFBundlePackageType</key><string>APPL</string><key>NSMicrophoneUsageDescription</key><string>Only a try.</string></dict></plist>' $n $n > $A/Contents/Info.plist
  codesign --force --sign - --options runtime -i io.hemoglobin.helper$n $([ $2 = with ] && echo --entitlements /tmp/ears.plist) $A/Contents/MacOS/helper 2> /dev/null; codesign --force --sign - --options runtime $([ $1 = with ] && echo --entitlements /tmp/ears.plist) $A 2> /dev/null; codesign --verify --deep --strict $A || echo '  THE SIGNATURE IS BROKEN'; }
said() { echo "[$(asked)] heard outside $(few 6 /tmp/hear BlackHole 1 | cut -c1-34), the ear says $(cat /tmp/tone.hears 2>/dev/null)"; }
if [ -n "$ALONE" ]; then for right in without with; do app with $right; few 8 open -n $A --args alone queue; sleep 4; echo "  the app with the right, a program $right it that answers for itself plays: $(said), begun: $(cat /tmp/tone.spawn 2>/dev/null)"; [ -n "$(asked)" ] && press Don; pkill -9 -x tone; pkill -9 -x helper; sleep 1; done
else for pair in 'without with' 'with without' 'with with' 'without without'; do set -- $pair; echo "  the app $1, the program beside it $2 the right to hear"
  app $1 $2; (few 14 afplay /tmp/hum.wav &); few 8 open -n $A --args child hears; sleep 4; echo "    the one beside it listens: $(said)"; [ -n "$(asked)" ] && { press Allow; sleep 2; echo "      after Allow: $(said)"; }; pkill -9 -x tone; pkill -9 -x helper; pkill afplay; sleep 1
  app $1 $2; few 8 open -n $A --args queue; sleep 4; echo "    the app plays: $(said)"; [ -n "$(asked)" ] && press Don; pkill -9 -x tone; sleep 1
  app $1 $2; few 8 open -n $A --args child queue; sleep 4; echo "    the one beside it plays: $(said)"; [ -n "$(asked)" ] && press Don; pkill -9 -x tone; pkill -9 -x helper; sleep 1; done; fi
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/tones; true
