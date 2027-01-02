#!/bin/bash
. .github/mac-tools.sh
P=.github/probe
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; [ -x /tmp/things ] || swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
python3 -c '
import math, struct, wave
with wave.open("site/hum.wav", "wb") as w:
    w.setparams((2, 2, 44100, 0, "NONE", "")); w.writeframes(b"".join(struct.pack("<hh", *[int(9000 * math.sin(2 * math.pi * 600 * i / 44100))] * 2) for i in range(44100 * 60)))'
cat > site/hum.html <<'PAGE'
<!doctype html><title>Hum</title><audio id=a src=hum.wav loop></audio><button onclick="a.play()">Play</button> <button onclick="a.pause()">Pause</button> <button onclick="hear()">Hear</button> <button onclick="hear(true)">Take our own out</button>
<script>
let ctx, look, ears = 'no ears', last
const past = []
async function hear(clean = false) {
  last?.stop()
  try {
    let s = await navigator.mediaDevices.getUserMedia({ audio: true })
    const hole = (await navigator.mediaDevices.enumerateDevices()).find(d => d.kind === 'audioinput' && d.label.includes('BlackHole'))
    for (const t of s.getTracks()) t.stop()
    if (!hole) throw new Error
    s = await navigator.mediaDevices.getUserMedia({ audio: { deviceId: { exact: hole.deviceId }, echoCancellation: clean, noiseSuppression: false, autoGainControl: false } })
    const [t] = s.getTracks()
    last = t; ears = t.label
    t.onended = () => { ears = 'deaf'; look = null; setTimeout(hear, 500, clean) }
    ctx ??= new AudioContext; look = ctx.createAnalyser(); look.fftSize = 8192; look.smoothingTimeConstant = 0; ctx.createMediaStreamSource(s).connect(look)
  } catch (e) { ears = e.name; look = null; setTimeout(hear, 1000, clean) }
}
setInterval(() => {
  let now = '?'
  if (look) {
    const f = new Float32Array(look.frequencyBinCount); look.getFloatFrequencyData(f)
    let at = 0; for (let i = 1; i < f.length; i++) if (f[i] > f[at]) at = i
    now = f[at] < -90 ? '-' : `${Math.round(at * ctx.sampleRate / look.fftSize)}/${Math.round(f[at])}`
  }
  past.push(now); if (past.length > 12) past.shift()
  document.title = `${a.paused ? 'stands' : 'plays'} at ${a.currentTime.toFixed(1)}, ${ears}: ${past.join(' ')}`
}, 250)
</script>
PAGE
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1500; }
press() { /tmp/things press AXButton "$1" | tail -1; sleep ${2:-1}; }
yes() { for i in 1 2 3 4 5 6; do events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name is "Allow" or name is "OK")' | grep -q '^button' && break; sleep 0.5; done; sleep 1.5; }
use() { /tmp/use-sound ${1:-} | tail -1; }
make_app; tccutil reset Microphone io.hemoglobin.hemo > /dev/null
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch 2>&1 | tail -1; sudo killall coreaudiod; sleep 4; }
use Apple; rm -f out/said.txt; open --stderr $PWD/out/said.txt out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/hum.html; press Hear 1; press Allow 1; yes; press Play 4; title 'it plays elsewhere'
echo 'BlackHole becomes the usual one'; use BlackHole; sleep 1.5; title '2 s later'; sleep 2; title 'and again'
echo 'the other one does'; use Apple; sleep 3; title '3 s later'
echo 'and BlackHole once more'; use BlackHole; sleep 3; title '3 s later'
echo 'BlackHole goes away for 6 s, as a headset'; sudo mv /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver /tmp/; sudo killall coreaudiod; sleep 6; use; title 'without it'
sudo mv /tmp/BlackHole2ch.driver /Library/Audio/Plug-Ins/HAL/; sudo killall coreaudiod; sleep 3; use BlackHole; for i in 1 2 3 4; do sleep 3; title "it is back, $((i * 3)) s"; done
echo 'the sound server of macOS ends'; sudo killall coreaudiod; for i in 1 2 3 4; do sleep 3; title "$((i * 3)) s later"; done
echo 'it stands still for 12 s, as in a sleep'; c=$(pgrep -x coreaudiod); sudo kill -STOP $c; sleep 12; sudo kill -CONT $c; for i in 1 2 3; do sleep 3; title "$((i * 3)) s after that"; done
pmset -g cap | tr '\n' ' '; echo
press 'Take our own out' 5; title 'without what we play ourselves, as in a call'; press Hear 4; title 'and with it again'
press Pause 1; title 'it stands'; head -40 out/said.txt; top -l 2 -s 2 -stats pid,cpu,mem,command | grep hemo | tail -n $(pgrep hemo | wc -l)
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo
rm -r out/Hemoglobin.app
