#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/popups.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>popups</title><style>body { margin: 0; height: 3000px; font: 16px/24px sans-serif } body > * { position: absolute; left: 60px; box-sizing: border-box; height: 28px; margin: 0; font: inherit } input, select { width: 200px }</style>
<select style="top: 340px"><option>One<option selected>Two<option>Three<option>Four</select><input type=date value="2026-12-24" style="top: 400px"><input list=l id=s style="top: 460px"><datalist id=l><option>apple<option>avocado<option>apricot</datalist>
<a href="/second.html" title="The tip of this link" style="top: 520px; width: 200px">a link with a tip</a><input type=color value="#cc3344" style="top: 580px">
<script>scrollTo(0, 300); const say = () => { const v = visualViewport, z = devicePixelRatio * v.scale; document.title = `popups ${z.toFixed(4)} ${((v.pageLeft) * z).toFixed(1)} ${((v.pageTop) * z).toFixed(1)}` }; setInterval(say, 250); say()</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
for which in ${WHO:-trial chrome}; do for how in ${HOW:-top side full}; do [ $which = chrome ] && [ $how != top ] && continue
  case $which in chrome) [ -x "$C" ] || continue; W='process "Google Chrome"'; top=$((30 + 87)); ("$C" --user-data-dir=/tmp/c-popups --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/popups.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) W=$US; top=$((30 + 81)); D="$HOME/Library/Application Support/hemo"; rm -rf "$D" /tmp/m; mkdir -p "$D/default" /tmp/m; [ $how = side ] && echo 'side 240' > "$D/default/side" && top=38; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/popups.html key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 640}" > /dev/null; sleep 0.8; left=5; [ $how = side ] && left=245; [ $how = full ] && { hands key 3 cmd ctrl wait 2800; left=0 top=81; }
  for z in 100 150 67 pinch; do hands key 29 cmd wait 500; case $z in 150) hands key 24 cmd wait 300 key 24 cmd wait 300 key 24 cmd wait 300; [ $which = chrome ] || true;; 67) hands key 27 cmd wait 300 key 27 cmd wait 300 key 27 cmd wait 300 key 27 cmd wait 300;; pinch) hands move $((left + 120)) $((top + 100)) wait 200 pinch 0.05 8 wait 700;; esac; sleep 0.6
    read -r _ s ox oy _ <<< "$(events "get name of window 1 of $W")"; T="$which-$how-$z"; echo "    $T: scale $s, begins at $ox $oy, page at $left $top"
    spot() { awk -v l=$left -v t=$top -v s=$s -v ox=$ox -v oy=$oy -v x=$1 -v y=$2 'BEGIN { printf "%d %d", l + x * s - ox, t + y * s - oy }'; }
    hands click $(spot 160 354) wait 900; shot "$T-select"; hands key 53 wait 400
    hands click $(spot 248 414) wait 900; shot "$T-date"; hands key 53 wait 400
    hands click $(spot 100 474) wait 200 type a wait 900; shot "$T-list"; hands key 53 wait 300 key 51 wait 200
    hands right $(spot 100 532) wait 900; shot "$T-menu"; hands key 53 wait 400
    hands move $(spot 300 560) wait 300 move $(spot 104 533) wait 60 move $(spot 100 532) wait 2200; shot "$T-tip"; hands move $(spot 330 640) wait 300
    hands click $(spot 160 594) wait 1200; shot "$T-colour"; hands key 53 wait 500; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-popups;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
