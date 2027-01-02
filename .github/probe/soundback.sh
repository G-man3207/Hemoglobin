#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe
clang -framework CoreAudio -framework CoreFoundation -o /tmp/use-sound $P/use-sound.c 2>&1 | grep error; clang -framework CoreAudio -framework CoreFoundation -o /tmp/hear $P/hear.c 2>&1 | grep error; [ -x /tmp/things ] || swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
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
press() { /tmp/things press AXButton "$1" | tail -1 > /dev/null; sleep ${2:-1}; }
yes() { for i in 1 2 3 4 5 6; do events 'tell process "UserNotificationCenter" to click (first button of window 1 whose name is "Allow" or name is "OK")' | grep -q '^button' && break; sleep 0.5; done; sleep 1.5; }
[ -d /Library/Audio/Plug-Ins/HAL/BlackHole2ch.driver ] || { HOMEBREW_NO_AUTO_UPDATE=1 brew install --quiet blackhole-2ch > /dev/null 2>&1; sudo killall coreaudiod; sleep 4; }; /tmp/use-sound BlackHole | tail -1
curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.1}/Hemoglobin-macos-arm64.zip
now() { python3 -c 'import time; print(int(time.time() * 1000))'; }
ours() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | awk '{ print $NF }'; }
other() { /tmp/hear BlackHole 0.25 2>/dev/null | awk '{ print $1 }'; }
after() { # WHAT: both, twice a second for 16 s at the most
  local t0=$(now) a= b= x y seen=; for i in $(seq 40); do x=$(ours); y=$(other); [ -z "$a" ] && [[ $x = 59*/* || $x = 60*/* ]] && a=$(($(now) - t0)); [ -z "$b" ] && [[ $y = 59*/* || $y = 60*/* ]] && b=$(($(now) - t0)); seen="$seen $x|$y"; [ -n "$a" ] && [ -n "$b" ] && break; done; echo "    $1: the player after ${b:-never} ms, the microphone after ${a:-never} ms"; [ -n "$a" ] && [ -n "$b" ] || echo "      $seen"; }
for round in $(seq ${ROUNDS:-2}); do for which in ${WHO:-old trial}; do echo "  $which"; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6
  go http://127.0.0.1:8765/hum.html; press Hear 1; press Allow 1; yes; press Play 4; echo "    before: the page hears $(ours), somebody else $(other)"
  for i in $(seq ${N:-3}); do sudo killall coreaudiod; after "its end, $i"; sleep 2; c=$(pgrep -x coreaudiod); sudo kill -STOP $c; sleep 4; sudo kill -CONT $c; after "it stood still for 4 s, $i"; sleep 2; done
  hands key 12 cmd wait 2500; pkill -x hemo; sleep 1; done; done; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
