#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; few() { perl -e 'alarm shift; exec @ARGV' "$@" 2>/dev/null; }
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
python3 -c '
import math, struct, wave
for name in ("/tmp/hum.wav", "site/hum.wav"):
    with wave.open(name, "wb") as w:
        w.setparams((2, 2, 48000, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 48000))] * 2) for i in range(48000 * 60)))'
echo '<!doctype html><title>Tone</title><audio id=a src=hum.wav loop></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%; font-size: 40px" onclick="a.play()">Play</button><script>setInterval(() => { document.title = `Tone ${a.paused ? "stands" : "plays"} at ${a.currentTime.toFixed(1)}` }, 200)</script>' > site/tone.html
cat > site/mic.html <<'PAGE'
<!doctype html><title>Mic</title><button id=b style="position: fixed; inset: 0; width: 100%; height: 100%; font-size: 40px">Hear</button><script>
let said = 'waits', level = 'nothing', last
b.onclick = async () => { const from = performance.now(); last?.getTracks().forEach(t => t.stop()); said = 'asks'; try {
  last = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false } }); const there = performance.now(), ctx = new AudioContext; await ctx.resume(); const look = ctx.createAnalyser(); look.fftSize = 4096; ctx.createMediaStreamSource(last).connect(look); let first = 0
  const names = (await navigator.mediaDevices.enumerateDevices()).filter(d => d.kind === 'audioinput').map(d => d.label).join('+')
  const f = new Float32Array(look.frequencyBinCount); said = `yes after ${Math.round(there - from)} ms`; clearInterval(b.t); b.t = setInterval(() => { look.getFloatFrequencyData(f); let at = 0; for (let i = 1; i < f.length; i++) if (f[i] > f[at]) at = i; if (f[at] > -60 && !first) first = Math.round(performance.now() - from); level = `${f[at] > -60 ? Math.round(at * ctx.sampleRate / 4096) + ' Hz' : 'silence'}, first sound after ${first} ms, ${names}` }, 20)
} catch (e) { said = e.name } }
setInterval(() => { document.title = `Mic: ${said}, ${level}` }, 100)</script>
PAGE
asked() { few 6 osascript -e 'tell application "System Events" to tell process "UserNotificationCenter" to get value of every static text of window 1' | cut -c1-170; }
press() { few 6 osascript -e "tell application \"System Events\" to tell process \"UserNotificationCenter\" to click (first button of window 1 whose name starts with \"$1\")" > /dev/null; sleep 1; }
out() { few 6 /tmp/hear BlackHole 1 | cut -c1-34; }; name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-150; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
sense() { ps -axo rss,command | grep '[M]acOS/calls --sense\|[h]emo --sense' | awk '{ printf "%.0f MB %s; ", $1 / 1024, $2 }'; pgrep -fl -- '--sense' | cut -c1-90 | tr '\n' ' '; }
mic() { echo "    $1"; go http://127.0.0.1:8765/mic.html; hands click $(at 480 400) wait 1500; /tmp/things press AXButton Allow | tail -1 | sed 's/^/      our own question: /'; sleep 2; q=$(asked); echo "      macOS asks [$q]"; [ -n "$q" ] && { shot "$2-asks"; press Allow; sleep 2; }; sleep 1; echo "      $(name)"; echo "      the process: $(sense)"
  hands click $(at 480 400) wait 2500; echo "      once more: $(name), macOS asks [$(asked)]"; hands key 13 cmd wait 1500; echo "      the tab closed: [$(sense)]"; [ "$(events "count windows of $US")" = 0 ] && { events "click menu item \"New Window\" of menu 1 of menu bar item \"File\" of menu bar 1 of $US" > /dev/null; sleep 1.5; }; }
for which in ${WHO:-old trial}; do echo "=== $which"; while [ -n "$(asked)" ]; do press Don; done; tccutil reset Microphone io.hemoglobin.hemo > /dev/null 2>&1; tccutil reset Microphone io.hemoglobin.hemo.calls > /dev/null 2>&1; rm -rf "$H" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; A=/tmp/m/Hemoglobin.app
  [ "$WORDS" = 0 ] && { for k in NSCameraUsageDescription NSMicrophoneUsageDescription; do plutil -remove $k $A/Contents/Info.plist; done; codesign -d --entitlements /tmp/r.plist --xml $A 2>/dev/null; codesign --force --sign - --options runtime --entitlements /tmp/r.plist $A 2>&1 | grep -v replacing; echo "  words left: $(plutil -p $A/Contents/Info.plist | grep -c 'NSCamera\|NSMicro')"; }
  $A/Contents/MacOS/hemo --version; codesign --verify --deep --strict $A && echo '  the signature is whole'; echo "  rights: $(codesign -d --entitlements - --xml $A 2>/dev/null | grep -o 'device.[a-z-]*\|personal[a-z.-]*' | tr '\n' ' ')"; ls -l $A/Contents/MacOS/hemo $A/Contents/Resources/calls/Hemoglobin.app/Contents/MacOS/calls 2>/dev/null | awk '{ print "  " $5, $9 }' | sed 's#/tmp/m/##'
  open $A; sleep 6; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {960, 700}" > /dev/null; go http://127.0.0.1:8765/tone.html; hands click $(at 480 400) wait 3000; q=$(asked); echo "    A PAGE PLAYS: macOS asks [$q], outside $(out), $(name)"; [ -n "$q" ] && { shot "$which-plays"; press Don; sleep 1; echo "      after Don't Allow: outside $(out)"; tccutil reset Microphone io.hemoglobin.hemo > /dev/null 2>&1; }; hands key 17 cmd wait 500
  hands key 18 cmd wait 300 key 13 cmd wait 700; (few 120 afplay /tmp/hum.wav &); sleep 1; mic 'A PAGE WANTS THE MICROPHONE' "$which"; ls ~/Library/Caches/hemo 2>/dev/null | tr '\n' ' '; echo; hands key 12 cmd wait 2500; pkill afplay
  python3 - "$A/Contents/MacOS/hemo" <<'PY'
import subprocess, sys
f = sys.argv[1]; b = open(f, 'rb').read(); v = subprocess.run([f, '--version'], capture_output=True, text=True).stdout.split()[-1].encode(); open(f, 'wb').write(b.replace(v, b'0.7.9'))
PY
  codesign -d --entitlements /tmp/r.plist --xml $A 2>/dev/null; codesign --force --sign - --options runtime --entitlements /tmp/r.plist $A 2>&1 | grep -v replacing; $A/Contents/MacOS/hemo --version; open $A; sleep 6; (few 60 afplay /tmp/hum.wav &); mic 'THE NEXT VERSION' "$which-next"; hands key 12 cmd wait 2500; pkill -x hemo; pkill afplay; sleep 1; done
few 8 open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone'; sleep 6; shot 'settings'; pkill -x 'System Settings'
/tmp/use-sound Apple > /dev/null; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i 'hemo\|calls'; rm -rf /tmp/m "$H"; true
