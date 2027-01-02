#!/bin/bash
. .github/mac-tools.sh
P=.github/probe
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error
python3 -c '
import math, struct, wave
with wave.open("site/tone.wav", "wb") as w:
    w.setparams((2, 2, 44100, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 1000 * i / 44100))] * 2) for i in range(44100 * 60)))'
cat > site/senses.html <<'PAGE'
<!doctype html><title>Senses</title><style>* { font: 20px/30px system-ui }</style>
<button onclick="ask({ video: true })">See</button> <button onclick="ask({ audio: true })">Hear</button> <button onclick="ask({ audio: true, video: true })">Both</button> <button onclick="stop()">Stop</button> <button onclick="list()">List</button>
<p id=p></p><video id=v autoplay muted width=480></video>
<script>
let s, said = 'nothing yet', heard = '', turns = 0, a, look
const list = async () => { said = (await navigator.mediaDevices.enumerateDevices()).map(d => `${d.kind} “${d.label}” ${d.deviceId.length}`).join(', ') || 'no devices' }
const stop = () => { for (const t of s?.getTracks() ?? []) t.stop(); said = 'stopped'; look = null }
async function ask(what) {
  const from = performance.now()
  said = 'asks'
  try {
    s = await navigator.mediaDevices.getUserMedia(what)
    said = `got ${s.getTracks().map(t => `${t.kind} “${t.label}”`)} after ${Math.round(performance.now() - from)} ms`
    for (const t of s.getTracks()) t.onended = () => { said = `the ${t.kind} is over`; look = null }
    if (s.getVideoTracks().length) { v.srcObject = s; const { width, height, frameRate } = s.getVideoTracks()[0].getSettings(); said += ` ${width}x${height} at ${Math.round(frameRate)}` }
    if (s.getAudioTracks().length) { a = new AudioContext; look = a.createAnalyser(); look.fftSize = 8192; a.createMediaStreamSource(s).connect(look) }
  } catch (e) { said = `${e.name}: ${e.message}` }
}
let shown = 0
const count = () => { shown++; v.requestVideoFrameCallback(count) }
v.requestVideoFrameCallback?.(count)
setInterval(() => {
  turns++
  heard = ''
  if (look) {
    const f = new Float32Array(look.frequencyBinCount); look.getFloatFrequencyData(f)
    let at = 0; for (let i = 1; i < f.length; i++) if (f[i] > f[at]) at = i
    heard = ` hears ${Math.round(at * a.sampleRate / look.fftSize)} Hz at ${Math.round(f[at])} dB`
  }
  document.title = p.textContent = `${said}${heard}${shown ? ` ${shown} pictures` : ''} [${turns}]`
}, 250)
</script>
PAGE
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1500; }
press() { /tmp/things press AXButton "$1" | tail -1; sleep ${2:-1}; }
asked() { for i in $(seq 20); do for who in UserNotificationCenter CoreServicesUIAgent; do t=$(events "tell process \"$who\" to get {value of every static text, name of every button} of window 1"); case "$t" in *rror*) ;; *) echo "macOS asks ($who): $t"; return 0;; esac; done; sleep 0.5; done; echo 'macOS asks nothing'; return 1; }
answer() { events "tell process \"UserNotificationCenter\" to click (first button of window 1 whose name $1)" | head -c 200; echo; sleep 1.5; }
yes() { answer 'is "Allow" or name is "OK"'; }
senses() { ps -axo pid,ppid,stat,command | grep '[h]emo --sense' || echo '  no process has a device'; }
make_app; codesign -dv --entitlements - out/Hemoglobin.app 2>&1 | head -30
tccutil reset Camera io.hemoglobin.hemo; tccutil reset Microphone io.hemoglobin.hemo
start=$(date '+%Y-%m-%d %H:%M:%S')
echo '--- As it is'; /tmp/use-sound; open out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/senses.html
press List 2; title 'the devices, before anybody said yes'; press See 3; title 'a camera'; shot no-camera; press Hear 3; title 'a microphone, as it is'; shot 'as-it-is'; hands key 53; sleep 1
echo '--- With BlackHole'
HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch 2>&1 | tail -1; sudo killall coreaudiod; sleep 4; /tmp/use-sound BlackHole; /tmp/use-sound
go http://127.0.0.1:8765/senses.html; press List 2; title 'the devices'; press Hear 2; title 'our question'; shot our-question; press Allow 1
asked; shot 'macos-asks'; senses; title 'the page meanwhile'; sleep 2; title 'and two seconds later'; hands key 17 cmd wait 1000; title 'a new tab meanwhile'; hands key 13 cmd wait 800
answer 'begins with "Don"'; title 'after the no'; shot 'after-no'; senses
press 'Open its settings' 6; shot settings; events "tell process \"System Settings\" to get name of window 1"; pkill -x 'System Settings'; sleep 1; events "set frontmost of $US to true"; sleep 1
press Hear 3; title 'once more, macOS no longer asks'; asked | head -1
tccutil reset Microphone io.hemoglobin.hemo; sleep 1; press Hear 1; asked; yes; sleep 2; title 'after the yes'; senses; shot 'in-use'
afplay site/tone.wav & tone=$!; sleep 3; title 'a tone of 1000 Hz'; sleep 2; title 'still'; kill $tone; press List 2; title 'the devices after a yes'; top -l 2 -s 3 -stats pid,cpu,mem,command | grep hemo | tail -n $(pgrep hemo | wc -l)
press Stop 2; title stopped; senses; shot 'light-off'
press Hear 3; title 'again'; pkill -9 -f 'hemo --sense'; sleep 1.5; title 'when that process was killed'; senses
press Hear 3; title 'again'; echo 'the device goes away'; sudo mv /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver /tmp/; sudo killall coreaudiod; sleep 5; title 'without the device'; senses; sleep 8; title 'and 8 s later'; senses; press List 3; title 'the devices'
sudo mv /tmp/BlackHole2ch.driver /Library/Audio/Plug-Ins/HAL/; sudo killall coreaudiod; sleep 4; /tmp/use-sound BlackHole
press Hear 3; title 'it is back'; hands key 13 cmd wait 2000; echo 'its tab is closed'; senses
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"
echo '--- From a terminal'
tccutil reset Microphone io.hemoglobin.hemo
out/Hemoglobin.app/Contents/MacOS/hemo http://127.0.0.1:8765/senses.html & run=$!; sleep 6; press Hear 2; press Allow 1; asked; shot 'macos-asks-from-a-terminal'; yes; sleep 2; title 'after the yes'; senses
hands key 12 cmd wait 2500; wait $run
echo '--- The screen for a camera'
sudo sqlite3 '/Library/Application Support/com.apple.TCC/TCC.db' "insert or replace into access (service, client, client_type, auth_value, auth_reason, auth_version, indirect_object_identifier, flags) values ('kTCCServiceScreenCapture', 'io.hemoglobin.hemo', 0, 2, 3, 1, 'UNUSED', 0)"; sudo pkill -9 tccd; sleep 2
tccutil reset Camera io.hemoglobin.hemo; open --env HEMO_SCREEN=1 out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/senses.html; press List 2; title 'the devices'
press See 2; shot 'our-question-camera'; press Allow 1; asked; shot 'macos-asks-camera'; yes; sleep 4; title 'the screen as a camera'; shot 'sees-the-screen'; senses; sleep 3; title 'three seconds later'
top -l 2 -s 3 -stats pid,cpu,mem,command | grep hemo | tail -n $(pgrep hemo | wc -l); ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
press Stop 2; title 'stopped'; senses; press Both 4; events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' | head -c 100; sleep 1; title 'both at once'; senses; shot both; hands key 15 cmd wait 2500; title 'the page came anew'; senses
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"
echo '--- What macOS wrote about it'
log show --start "$start" --style compact --predicate 'subsystem == "com.apple.TCC" AND eventMessage CONTAINS "hemo"' 2>/dev/null | grep -i 'prompt\|entitlement\|attribut\|deny\|denied\|granted' | cut -c1-420 | tail -40
sudo -n log show --start "$start" --style compact --predicate 'eventMessage CONTAINS "deny" AND eventMessage CONTAINS "hemo("' 2>/dev/null | sed 's/.*hemo([0-9]*) //' | sort | uniq -c | sort -rn | grep deny | cut -c1-240 | head -40
rm -r out/Hemoglobin.app
