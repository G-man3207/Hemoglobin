#!/bin/bash
python3 - <<'PY'
import math, struct, wave
one = b''.join(struct.pack('<h', int(9000 * math.sin(2 * math.pi * i / 80))) for i in range(80))
with wave.open('site/warm.wav', 'wb') as w: w.setparams((1, 2, 48000, 0, 'NONE', '')); w.writeframes(one * 600 * 60)
PY
echo '<!doctype html><title>Warm</title><audio id=a src=warm.wav></audio><button style="position: fixed; inset: 0; width: 100%; height: 100%" onclick="a.play()">Play</button><script>setInterval(() => { document.title = `Warm ${a.currentTime.toFixed(1)}` }, 200)</script>' > site/warm.html
warm() { local x y w1 h1; rm -rf "$HOME/Library/Application Support/hemo"; open -a /tmp/m/Hemoglobin.app http://127.0.0.1:8765/warm.html; sleep 5; events "set frontmost of $US to true" > /dev/null; sleep 0.5; read -r x y w1 h1 <<< "$(place)"; hands click $((x + w1 / 2)) $((y + h1 * 2 / 3)) wait 800; allow; sleep 2; echo "  after yes to the microphone: $(events "get name of window 1 of $US" | cut -c1-12), heard: $(/tmp/gaps10 BlackHole 1.5 600 2>&1 | cut -c1-120)"; hands key 12 cmd wait 1200; pkill -x hemo; sleep 0.8; rm -rf "$HOME/Library/Application Support/hemo"; }
