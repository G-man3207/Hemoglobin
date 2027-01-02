#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error
python3 -c '
import math, struct, wave
with wave.open("site/hum.wav", "wb") as w:
    w.setparams((2, 2, 44100, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 44100))] * 2) for i in range(44100 * 60)))'
echo '<!doctype html><title>Tone</title><audio id=a src=hum.wav loop></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%; font-size: 40px" onclick="a.play()">Play</button><script>setInterval(() => { document.title = `Tone ${a.paused ? "stands" : "plays"} at ${a.currentTime.toFixed(1)}` }, 200)</script>' > site/tone.html
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }
asked() { for p in UserNotificationCenter universalAccessAuthWarn; do events "tell process \"$p\" to get value of static text 1 of window 1" | grep -v 'rror' | cut -c1-120; done | tr '\n' ' '; }
no() { events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name starts with "Don")' > /dev/null; sleep 1; }
heard() { /tmp/hear BlackHole 1 2>/dev/null | cut -c1-60; }
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip
for device in Apple BlackHole; do echo "  the device is $(/tmp/use-sound $device | tail -1)"; for which in ${WHO:-old trial chrome safari}; do
  while [ -n "$(asked)" ]; do no; done; tccutil reset Microphone io.hemoglobin.hemo > /dev/null 2>&1
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ear --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/tone.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/tone.html; sleep 8;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/tone.html key 36 wait 1500;; esac
  first=$(asked); events "set frontmost of $W to true" > /dev/null; read -r x y w h <<< "$(events "get {position, size} of window 1 of $W" | tr -d ,)"; hands click $((x + w / 2)) $((y + h * 2 / 3)) wait 4000
  echo "    $which: before the press [$first], playing [$(asked)], heard $(heard), $(events "get name of window 1 of $W" | cut -c1-40)"; shot "$device-$which"; [ -n "$(asked)" ] && { no; sleep 2; echo "      after Don't Allow: [$(asked)], heard $(heard), $(events "get name of window 1 of $W" | cut -c1-40)"; }
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ear;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; done
/tmp/use-sound Apple > /dev/null; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
