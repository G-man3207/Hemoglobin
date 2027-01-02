#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; W=$HOME/own; rm -rf $W; mkdir -p $W
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; clang -fobjc-arc -framework AVFoundation -framework AppKit -framework CoreMedia -framework AudioToolbox -framework CoreAudio -o /tmp/ears $P/ears.m 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
python3 -c '
import math, struct, wave
for name in ("/tmp/hum.wav", "site/hum.wav"):
    with wave.open(name, "wb") as w:
        w.setparams((2, 2, 48000, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 48000))] * 2) for i in range(48000 * 40)))'
echo '<!doctype html><title>Tone</title><audio id=a src=hum.wav loop></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%; font-size: 40px" onclick="a.play()">Play</button><script>setInterval(() => { document.title = `Tone ${a.paused ? "stands" : "plays"} at ${a.currentTime.toFixed(1)}` }, 200)</script>' > site/tone.html
few() { perl -e 'alarm shift; exec @ARGV' "$@" 2>/dev/null; }
events() { few 8 osascript -e "tell application \"System Events\" to $1" 2>&1; }
asked() { few 6 osascript -e 'tell application "System Events" to tell process "UserNotificationCenter" to get value of every static text of window 1' | cut -c1-160; }
press() { few 6 osascript -e "tell application \"System Events\" to tell process \"UserNotificationCenter\" to click (first button of window 1 whose name starts with \"$1\")" > /dev/null; sleep 1; }
out() { few 6 /tmp/hear BlackHole 1 | cut -c1-34; }
if [ -z "$NOBROWSERS" ]; then for who in 'Google Chrome' Hemoglobin Safari 'Microsoft Edge' Firefox; do
  app="/Applications/$who.app"; [ "$who" = Hemoglobin ] && { mkdir -p ~/Applications; rm -rf ~/Applications/Hemoglobin.app; ditto -xk /tmp/old.zip ~/Applications; app=~/Applications/Hemoglobin.app; }; [ -d "$app" ] || { echo "  $who isn't here"; continue; }
  echo "  $who $(defaults read "$app/Contents/Info.plist" CFBundleShortVersionString), rights: $(codesign -d --entitlements - --xml "$app" 2>/dev/null | grep -o 'device.audio-input' | head -1)"; id=$(defaults read "$app/Contents/Info.plist" CFBundleIdentifier); tccutil reset Microphone "$id" > /dev/null 2>&1
  case $who in 'Google Chrome'|'Microsoft Edge') open -n -a "$app" --args --user-data-dir=/tmp/p-c --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/tone.html;; Firefox) mkdir -p /tmp/p-f; open -n -a "$app" --args --profile /tmp/p-f --no-remote http://127.0.0.1:8765/tone.html;; *) open -a "$app" http://127.0.0.1:8765/tone.html;; esac; sleep 11
  p=$(basename "$(defaults read "$app/Contents/Info.plist" CFBundleExecutable)"); W1="(first process whose name is \"$([ "$who" = Firefox ] && echo firefox || echo "$p")\" and background only is false)"; events "set frontmost of $W1 to true" > /dev/null; first=$(asked); read -r x y w h <<< "$(events "get {position, size} of window 1 of $W1" | tr -d ,)"; hands click $((x + w / 2)) $((y + h * 2 / 3)) wait 4000
  echo "    before the press [$first], playing [$(asked)], outside $(out), $(events "get name of window 1 of $W1" | cut -c1-50)"; shot "asks-${who// /-}"; [ -n "$(asked)" ] && { press Don; sleep 1.5; echo "      after Don't Allow: outside $(out)"; }
  pkill -f "$app"; sleep 2; done; fi
printf '<?xml version="1.0"?><plist version="1.0"><dict><key>com.apple.security.device.audio-input</key><true/></dict></plist>' > /tmp/right.plist
plist() { printf '<?xml version="1.0"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>%s</string><key>CFBundleName</key><string>%s</string><key>CFBundleExecutable</key><string>%s</string><key>CFBundlePackageType</key><string>APPL</string>%s</dict></plist>' "$1" "$2" "$3" "$4"; }
WHY='<key>NSMicrophoneUsageDescription</key><string>It goes to websites that you let use your microphone, and to no others.</string><key>LSUIElement</key><true/>'; n=0; sign() { codesign --force --sign - --options runtime "$@" 2>&1 | grep -v replacing; }
told() { cat $EARS_SAY 2>/dev/null | awk 'NR == 1 { t = $1 } { $1 = "      +" ($1 - t) " ms"; print }' | cut -c1-150 | head -${1:-12}; }
echo '--- other ways to play, in an app that has the right'
for mode in ${MODES:-plays part engine renderer player}; do n=$((n + 1)); A=$W/Way$n.app; mkdir -p $A/Contents/MacOS; cp /tmp/ears $A/Contents/MacOS/ears; export EARS_SAY=$W/said$n; plist io.hemoglobin.try.way$n "Way $n" ears "$WHY" > $A/Contents/Info.plist; sign --entitlements /tmp/right.plist $A
  few 8 open -n $A --env EARS_SAY=$EARS_SAY --args $mode 10; sleep 4; q=$(asked); echo "  $mode: asked [$q], outside $(out)"; told 4; [ -n "$q" ] && press Don; pkill -9 -x ears; sleep 1; done
echo '--- the small app outside of ours'
A=$W/Outer.app; mkdir -p $A/Contents/MacOS $A/Contents/Resources; cp /tmp/ears $A/Contents/MacOS/ears; plist io.hemoglobin.try.outer Outer ears > $A/Contents/Info.plist; B=$A/Contents/Resources/Calls.app; mkdir -p $B/Contents/MacOS; cp /tmp/ears $B/Contents/MacOS/calls; plist io.hemoglobin.try.calls 'Hemoglobin' calls "$WHY" > $B/Contents/Info.plist; sign --entitlements /tmp/right.plist $B; sign $A; codesign --verify --deep --strict $A && echo '  the signature is whole'
for way in alone starts opens; do C=$HOME/Library/Caches/try-$way; rm -rf $C; mkdir -p $C; ditto $B $C/Calls.app; tccutil reset Microphone io.hemoglobin.try.calls > /dev/null 2>&1; export EARS_SAY=$W/said-$way; echo "  copied out, $way"
  for round in 'the first time' 'once more' 'after the app played' 'from another copy'; do rm -f $EARS_SAY; case $round in after*) few 8 open -n $A --env EARS_SAY=/tmp/none --args plays 3; sleep 2; echo "    the app plays: asked [$(asked)], outside $(out)"; pkill -9 -x ears; sleep 1;; from*) rm -rf $C; C=$HOME/Library/Caches/other-$way; rm -rf $C; mkdir -p $C; ditto $B $C/Calls.app;; esac
    (few 14 afplay /tmp/hum.wav &); sleep 0.7; t=$C/Calls.app/Contents/MacOS/calls; [ $way = opens ] && t=$C/Calls.app; few 8 open -n $A --env EARS_SAY=$EARS_SAY --args $way $t hears 2; sleep 3.5; q=$(asked); echo "    $round: asked [$q]"; [ -n "$q" ] && { shot "outside-$way"; press Allow; sleep 2.5; }; told 9; pkill -9 -x calls; pkill -9 -x ears; pkill afplay; sleep 1; done; done
/tmp/use-sound Apple > /dev/null; rm -rf $W ~/Library/Caches/try-* ~/Library/Caches/other-* ~/Applications/Hemoglobin.app; true
