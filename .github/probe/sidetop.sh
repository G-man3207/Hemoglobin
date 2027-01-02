#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/sidetop.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>top</title><style>body { margin: 0; font: 15px/24px sans-serif } header { position: fixed; inset: 0 0 auto 0; height: 44px; background: #dde; } header > * { position: absolute; top: 8px; height: 26px; margin: 0 } main { padding: 60px 40px }</style>
<header><a href="#gone" style="left: 40px; width: 120px">a link up here</a><button style="left: 220px; width: 90px">button</button><span style="left: 360px">words at the top of it</span></header><main id=m></main>
<script>m.innerHTML = Array.from({ length: 40 }, (_, i) => `<p>Line ${i} of a long text that nobody wants to select.</p>`).join('')
let links = 0, buttons = 0, held = 0, far = 0, drags = 0; const say = () => document.title = `link ${links}, button ${buttons}, moves held ${held} down to ${Math.round(far)}, drags ${drags}, selected ${getSelection().toString().length}`
document.querySelector('a').onclick = () => { links++; say() }; document.querySelector('button').onclick = () => { buttons++; say() }
addEventListener('pointermove', e => { if (e.buttons) held++, far = Math.max(far, e.clientY), say() }); addEventListener('dragstart', () => { drags++; say() }); document.addEventListener('selectionchange', say); say()</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.8}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; W=$US; D="$HOME/Library/Application Support/hemo"; rm -rf "$D" /tmp/m; mkdir -p "$D/default" /tmp/m; echo 'side 240' > "$D/default/side"; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6
  name() { events "get name of window 1 of $W" | sed 's/ — Hemoglobin//'; }; hands key 37 cmd wait 300 type 'http://127.0.0.1:8765/sidetop.html' key 36 wait 1500 key 3 cmd ctrl wait 2800 move 600 500 wait 800; shot "$which-side"; echo "  $which: $(name)"
  for i in $(seq ${N:-8}); do for x in 330 500 660; do hands click $x 21 wait 350; done; done; echo "    ${N:-8} clicks each on the link, the button and a word, 20 ms: $(name)"
  hands key 15 cmd wait 1200; for i in $(seq ${N:-8}); do for x in 330 500 660; do hands move $x 21 down $x 21 wait 90 up $x 21 wait 350; done; done; echo "    the same, 90 ms: $(name)"
  hands key 15 cmd wait 1200 move 610 21 down 610 21 drag 760 23 up 760 23 wait 500; echo "    a word pulled over with the mouse: $(name)"; shot "$which-side-picked"
  hands key 12 cmd wait 2000; pkill -x hemo; sleep 1; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
