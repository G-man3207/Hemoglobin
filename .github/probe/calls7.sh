#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; C=~/Library/Caches/hemo; few() { perl -e 'alarm shift; exec @ARGV' "$@" 2>/dev/null; }; A=~/Applications/Hemoglobin.app; S=$C/calls/Hemoglobin.app
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
python3 -c '
import math, struct, wave
for name in ("/tmp/hum.wav", "site/hum.wav"):
    with wave.open(name, "wb") as w:
        w.setparams((2, 2, 48000, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 48000))] * 2) for i in range(48000 * 60)))'
echo '<!doctype html><title>Tone</title><audio id=a src=hum.wav loop></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%; font-size: 40px" onclick="a.play()">Play</button><script>setInterval(() => { document.title = `Tone ${a.paused ? "stands" : "plays"} at ${a.currentTime.toFixed(1)}` }, 200)</script>' > site/tone.html
echo '<!doctype html><title>Which</title><script>setInterval(async () => { const all = await navigator.mediaDevices.enumerateDevices(); document.title = `Which: ${all.map(d => d.kind + " “" + d.label + "”").join(", ")}` }, 1000)</script>' > site/which.html
cat > site/mic.html <<'PAGE'
<!doctype html><title>Mic</title><button id=b style="position: fixed; inset: 0; width: 100%; height: 100%; font-size: 40px">Hear</button><script>
let said = 'waits', level = 'nothing', last
b.onclick = async () => { const from = performance.now(); last?.getTracks().forEach(t => t.stop()); said = 'asks'; level = 'nothing'; try {
  last = await navigator.mediaDevices.getUserMedia({ audio: { echoCancellation: false, noiseSuppression: false, autoGainControl: false } }); const there = performance.now(), ctx = new AudioContext; await ctx.resume(); const look = ctx.createAnalyser(); look.fftSize = 4096; ctx.createMediaStreamSource(last).connect(look); let first = 0
  last.getTracks()[0].onended = () => { said = 'the track has ended' }; const f = new Float32Array(look.frequencyBinCount); said = `yes after ${Math.round(there - from)} ms`; clearInterval(b.t); b.t = setInterval(() => { look.getFloatFrequencyData(f); let at = 0; for (let i = 1; i < f.length; i++) if (f[i] > f[at]) at = i; if (f[at] > -60 && !first) first = Math.round(performance.now() - from); level = `${f[at] > -60 ? Math.round(at * ctx.sampleRate / 4096) + ' Hz' : 'silence'}, first sound after ${first} ms` }, 20)
} catch (e) { said = e.name } }
setInterval(() => { document.title = `Mic: ${said}, ${level}` }, 100)</script>
PAGE
asked() { few 6 osascript -e 'tell application "System Events" to tell process "UserNotificationCenter" to get value of every static text of window 1' | cut -c1-90; }
press() { few 6 osascript -e "tell application \"System Events\" to tell process \"UserNotificationCenter\" to click (first button of window 1 whose name starts with \"$1\")" > /dev/null; sleep 1; }
out() { few 6 /tmp/hear BlackHole 1 | cut -c1-34; }; name() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-150; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
tcc() { echo "    macOS keeps: $(sqlite3 "$HOME/Library/Application Support/com.apple.TCC/TCC.db" "select service || ' ' || client || ' ' || auth_value from access where client like '%hemoglobin%' order by client, service" 2>&1 | sed 's/kTCCService//' | tr '\n' ',')"; }
runs() { ps -axo rss,comm | grep '/calls$\|/hemo$' | awk '{ n = split($2, p, "/"); printf "%s %.0f MB, ", p[n], $1 / 1024 }'; ps -axo rss,command | grep '[h]emo --sense' | awk '{ printf "sense %.0f MB, ", $1 / 1024 }'; }
enter() { open $A; echo "    open: $?"; sleep 6; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {960, 700}" > /dev/null; sleep 1; }
hum() { pkill afplay; (few 200 afplay /tmp/hum.wav &); sleep 0.5; }
call() { hum; go http://127.0.0.1:8765/mic.html; hands click $(at 480 400) wait 1500; echo "    $1: our own question: $(/tmp/things press AXButton Allow | tail -1)"; sleep 2; q=$(asked); echo "      macOS asks [$q]"; [ -n "$q" ] && { shot "$2-asks"; press Allow; sleep 2; }; sleep 1; echo "      $(name)"; hands click $(at 480 400) wait 2500; echo "      once more: $(name), macOS asks [$(asked)]; runs: $(runs)"; }
while [ -n "$(asked)" ]; do press Don; done; for i in hemo hemo.calls; do tccutil reset All io.hemoglobin.$i > /dev/null 2>&1; done; rm -rf "$H" $C $A; mkdir -p ~/Applications
echo '--- 0.7.2, which may hear'; ditto -xk /tmp/old.zip ~/Applications; $A/Contents/MacOS/hemo --version; enter; call 'a call' old; tcc; hands key 12 cmd wait 2500
echo '--- The next one takes its place'; rm -rf $A; ditto -xk /tmp/trial.zip ~/Applications; $A/Contents/MacOS/hemo --version; codesign --verify --strict --deep $A && echo '    the signature is whole'; for x in $A $A/Contents/Resources/calls/Hemoglobin.app; do echo "    may: $(codesign -d --entitlements - --xml $x 2>/dev/null | grep -o 'device\.[a-z-]*\|personal-information.[a-z]*' | tr '\n' ' ') $(stat -f %z $x/Contents/MacOS/*)"; done
enter; go http://127.0.0.1:8765/tone.html; hands click $(at 480 400) wait 3000; echo "    a page plays: macOS asks [$(asked)], outside $(out), $(name)"; go http://127.0.0.1:8765/which.html 2500; echo "    which devices, without a yes: $(name)"; tcc; echo "    in Caches: $(ls $C/calls 2>&1 | tr '\n' ' ')"
call 'the first call' first; tcc; echo "      the copy: $(codesign --verify --strict $S 2>&1 && echo whole), the same: $(cmp $S/Contents/MacOS/calls $A/Contents/Resources/calls/Hemoglobin.app/Contents/MacOS/calls && echo yes)"
echo '--- Its process crashes'; pgrep -f -- '^hemo --sense' > /dev/null && echo '    it runs'; pkill -SEGV -f -- '^hemo --sense'; sleep 2.5; echo "    $(name); reports: $(ls ~/Library/Logs/DiagnosticReports | grep -c calls), macOS says: [$(few 6 osascript -e 'tell application "System Events" to get value of every static text of window 1 of (every process whose name contains "Problem Reporter" or name contains "UserNotification")' | cut -c1-120)]"; hands click $(at 480 400) wait 2500; echo "    again: $(name), macOS asks [$(asked)]"
echo '--- The caches are deleted meanwhile'; rm -rf $C/calls; hands click $(at 480 400) wait 2500; echo "    $(name), macOS asks [$(asked)], there: $(ls $C/calls | tr '\n' ' ')"
echo '--- Two tabs at once, and one closes'; hands key 17 cmd wait 500; go http://127.0.0.1:8765/mic.html; hands click $(at 480 400) wait 2500; echo "    $(name); runs: $(runs)"; hands key 13 cmd wait 1500; echo "    after it closed: $(name); runs: $(runs)"
echo '--- Quit during a call'; hands key 12 cmd wait 3000; echo "    left: $(runs)"
echo '--- It came by a browser, and the user has opened it: the mark is on every file, and on the app itself it says so'; find $A -print0 | xargs -0 xattr -w com.apple.quarantine '0083;69537b2a;Safari;11111111-2222-3333-4444-555555555555'; xattr -w com.apple.quarantine '01c3;69537b2a;Safari;11111111-2222-3333-4444-555555555555' $A; rm -rf $C/calls; enter; q=$(events 'tell process "CoreServicesUIAgent" to get value of every static text of window 1' | grep -v rror | cut -c1-160); echo "    macOS says: [$q]"; [ -n "$q" ] && { shot 'marked'; events 'tell process "CoreServicesUIAgent" to click (first button of window 1 whose name starts with "Open")' > /dev/null; sleep 5; }; call 'a call' marked; echo "      marks of the copy: [$(find $S -print0 2>/dev/null | xargs -0 xattr 2>/dev/null | sort | uniq -c | tr '\n' ' ')]"; hands key 12 cmd wait 2500
echo '--- The next version'; rm -rf $A; ditto -xk /tmp/trial.zip ~/Applications; python3 - "$A/Contents/MacOS/hemo" <<'PY'
import subprocess, sys
f = sys.argv[1]; b = open(f, 'rb').read(); v = subprocess.run([f, '--version'], capture_output=True, text=True).stdout.split()[-1].encode(); open(f, 'wb').write(b.replace(v, b'0.7.9'))
PY
codesign -d --entitlements /tmp/r.plist --xml $A 2>/dev/null; codesign --force --sign - --options runtime --entitlements /tmp/r.plist $A 2>&1 | grep -v replacing; $A/Contents/MacOS/hemo --version; enter; call 'a call' next; tcc
few 8 open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone'; sleep 14; shot 'settings'; echo "    the settings list: $(events 'tell process "System Settings" to get name of every checkbox of entire contents of window 1' | cut -c1-200)"; pkill -x 'System Settings'
cat > /tmp/icons.swift <<'S'
import Cocoa
for (i, path) in CommandLine.arguments.dropFirst().enumerated() { let icon = NSWorkspace.shared.icon(forFile: path); let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 128, pixelsHigh: 128, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep); icon.draw(in: NSRect(x: 0, y: 0, width: 128, height: 128)); try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: "out/icon-\(i).png")) }
S
swiftc -o /tmp/icons /tmp/icons.swift 2>&1 | grep error; /tmp/icons $A $S
hands key 12 cmd wait 2500; pkill afplay; /tmp/use-sound Apple > /dev/null; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i 'hemo\|calls'; rm -rf $A "$H" $C; true
