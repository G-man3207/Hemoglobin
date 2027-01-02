#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/lists.html <<'PAGE'
<!doctype html><html lang=en><title>x</title><style>body { margin: 0; font: 20px/40px system-ui } button { position: absolute; left: 20px; width: 200px; height: 40px }</style><button id=a style="top: 20px">Choose</button><button id=b style="top: 80px">Small window</button><input id=f type=file hidden>
<script>
let asked = 0, said = ''; const say = () => document.title = `lists asked ${asked} ${said}`
const pick = () => { asked++; say(); const f = Object.assign(document.createElement('input'), { type: 'file' }); f.oncancel = () => { said += 'c'; say() }; f.onchange = () => { said += 'f'; say() }; f.click() }
a.onclick = pick; onkeydown = e => { if (e.key === 'u' && e.ctrlKey) { e.preventDefault(); pick() } }
b.onclick = () => { const w = open('lists.html?small', 'small', 'width=420,height=260,left=560,top=120'); setTimeout(() => { w.close(); said += 'w'; say() }, 6000) }
if (location.search) said = 'small '; say()
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.7}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-safari chrome old}; do
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; top=87; ("$C" --user-data-dir=/tmp/c-lists --no-first-run --no-default-browser-check --disable-popup-blocking --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; app=Safari; top=52; open -a Safari http://127.0.0.1:8765/second.html; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; top=81; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6;; esac
  echo "  $which"; open -a "$app" "http://127.0.0.1:8765/lists.html"; sleep 2.5; events "set position of window 1 of $W to {0, 30}" > /dev/null; events "set size of window 1 of $W to {700, 560}" > /dev/null; sleep 1; y=$((30 + top + 40))
  list() { local n; n=$(events "get count of (every sheet of every window of $W)" | tr -cd '0-9,'); echo "$(events "get name of every window of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome//g') | sheets ${n:-?}"; }
  step() { sleep "${2:-1.5}"; echo "    $1: $(list)"; }
  step begins 0; for i in 1 2 3; do hands click 120 $y wait 1200; step "a click, $i" 0.6; hands key 53 wait 700; done; step 'after three with Escape' 0.3
  for i in 1 2; do hands key 32 ctrl wait 1200; step "Control+U, $i" 0.6; hands key 53 wait 700; done
  hands click 120 $((y + 60)) wait 1800; step 'the small window' 0; hands key 32 ctrl wait 1200; step 'its list' 0.3; shot "$which-small"; step 'six seconds later' 5; hands key 53 wait 500; events "set frontmost of $W to true" > /dev/null; hands click 120 $y wait 1400; step 'and a list in the first one' 0.4; shot "$which-first"; hands key 53 wait 700
  hands click 120 $y wait 1300; step 'a list again' 0.3; hands key 13 cmd wait 1200; step 'Command+W while it is open' 0.3; shot "$which-close"; hands key 53 wait 600 key 53 wait 400
  open -a "$app" "http://127.0.0.1:8765/lists.html"; sleep 2.5; events "set position of window 1 of $W to {0, 30}" > /dev/null; events "set size of window 1 of $W to {700, 560}" > /dev/null; sleep 0.6; hands click 120 $y wait 1400; step 'a new page and its list' 0.4; shot "$which-next"; hands key 53 wait 500; step 'at the end' 0.3
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-lists;; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
