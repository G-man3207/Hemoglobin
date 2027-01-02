#!/bin/bash
. .github/mac-tools.sh; set +u; head -c 300000 /dev/urandom > site/sea.bin
cat > site/savepairs.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>savepairs</title><style>a, button { position: absolute; left: 40px; width: 200px; height: 40px; background: #cde; font: 16px sans-serif }</style>
<a href="sea.bin" download style="top: 40px">sea</a><button style="top: 100px" onclick="document.documentElement.requestFullscreen()">fill the screen</button><button style="top: 160px" onclick="open('savepairs.html?small', 'small', 'width=420,height=300')">small window</button>
<button style="top: 220px" onclick="setTimeout(() => { const a = document.createElement('a'); a.href = 'sea.bin'; a.download = 'later.bin'; a.click() }, 4000)">in four seconds</button><a href="second.html" style="top: 280px">a link</a>
<script>const say = () => document.title = `savepairs ${location.search.slice(1)} ${document.fullscreenElement ? 'fills' : 'plain'} ${innerWidth}x${innerHeight} ${document.hasFocus() ? 'keys' : 'no keys'}`; setInterval(say, 300); say()</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
W=$US; name() { events "get name of window 1 of $W" | sed 's/ — Hemoglobin//' | cut -c1-90; }; sheets() { events "count sheets of window 1 of $W" | grep -o '^[0-9]*$' || echo none; }
have() { sleep ${2:-1}; echo "    $1: Downloads [$(ls -A ~/Downloads | grep -v '^\.DS\|^\.local' | tr '\n' ' ')], the window: $(name), sheets $(sheets), whole screen $(events "get value of attribute \"AXFullScreen\" of window 1 of $W" | cut -c1-5)"; }
start() { pkill -x hemo; sleep 1; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m ~/Downloads/*; profile="$HOME/Library/Application Support/hemo/default"; mkdir -p "$profile" /tmp/m; echo on > "$profile/ask-save"; [ -n "$1" ] && echo "$1" > "$profile/side"; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; go; }
go() { hands key 37 cmd wait 300 type "http://127.0.0.1:8765/savepairs.html" key 36 wait 1300; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 640}" > /dev/null; sleep 0.8; }
L=5 O=111; click() { hands click $((L + 100)) $((O + $1)); sleep ${2:-1.8}; }
start; echo '  on the whole screen'; hands key 3 cmd ctrl wait 2800; L=0 O=81; click 60; have 'the panel' 0; shot full-panel; hands key 53; have 'Escape'; click 60; hands key 36; have 'and once more with Return' 1.5; shot full-after; hands key 3 cmd ctrl wait 2500; have 'back from there'
start; echo '  the page fills the screen'; click 120 2.8; have 'it does' 0; hands click 100 60 wait 1800; have 'a link there' 0; shot fills-panel; hands key 36; have 'Return' 1.5; shot fills-after; hands key 53 wait 1500; have 'Escape'
start 'side 240'; echo '  tabs at the side'; L=245 O=38; click 60; have 'the panel' 0; shot side-panel; hands key 36; have 'Return'; L=5 O=111
start; echo '  a private window'; hands key 45 cmd shift wait 1800; go; click 60; have 'the panel' 0; shot private-panel; hands key 36; have 'Return'
start; echo '  a small window of the page'; click 180 2.5; have 'it is there' 0; read -r x y w h <<< "$(place)"; hands click $((x + 100)) $((y + h - 300 + 60)) wait 1800; have 'its link' 0; shot small-panel; hands key 36; have 'Return'; hands key 13 cmd wait 900; have 'closed'
start; echo '  Command+S'; hands click 700 500 key 1 cmd wait 1800; have 'the panel' 0; shot page-panel; hands key 36; have 'Return' 2; echo '  a link with Option'; hands press 100 $((O + 300)) alt wait 1800; have 'the panel' 0; hands key 36; have 'Return'
start; echo '  another program is in front when it comes'; click 240 0.3; open -a TextEdit; sleep 5; have 'TextEdit in front' 0; echo "    in front: $(events 'get name of first process whose frontmost is true')"; shot behind-panel; pkill TextEdit; sleep 1; events "set frontmost of $W to true" > /dev/null; sleep 1; hands key 36; have 'back, and Return' 1.5; shot behind-after
hands key 12 cmd wait 1500; echo "  so many are left: $(pgrep -x hemo | wc -l | tr -d ' ')"; pkill -x hemo; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Downloads/*; true
