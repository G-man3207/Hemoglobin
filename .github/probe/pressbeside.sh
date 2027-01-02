#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/pressbeside.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>beside</title><style>body { margin: 0 0 0 60px; font: 20px/30px sans-serif; width: 420px } p { margin: 0; padding: 0 } #b { margin: 40px 0 } .far { position: absolute; left: 60px; top: 420px }</style>
<p style="height: 20px"></p><p id=a>First one stands here and is short</p><p id=b>Second one that is selected and goes over some lines of this page, which is narrow enough for that, and ends early</p><p id=c>Third one stands here and is short</p><p class=far id=d>Alone, far below</p>
<script>
let heard = ''; const at = x => { const r = x.getBoundingClientRect(); return `${Math.round(r.top)}+${Math.round(r.height)}` }
const say = () => document.title = `beside ${Math.max(0, screenX + outerWidth - innerWidth)} ${screenY + outerHeight - innerHeight} [${heard}] selected "${String(getSelection()).slice(0, 70)}" b ${at(b)} c ${at(c)}`
addEventListener('dragstart', e => { heard += 'dragstart ' + (e.target.id || e.target.parentNode?.id || e.target.nodeName); say() }); document.onselectionchange = say
onkeydown = e => { const x = { 1: b, 2: a, 3: d }[e.key]; if (x) { heard = ''; getSelection().selectAllChildren(x); say() } }; say()
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
said() { events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//' | cut -c1-260; }
for which in ${WHO:-trial chrome safari}; do echo "  $which"; left=5
  case $which in chrome) [ -x "$C" ] || continue; W='process "Google Chrome"'; top=117; ("$C" --user-data-dir=/tmp/c-beside --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/pressbeside.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; top=82; open -a Safari http://127.0.0.1:8765/pressbeside.html; sleep 8;;
    *) W=$US; top=111; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/pressbeside.html key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 640}" > /dev/null; sleep 0.8; hands click 700 600 wait 300; echo "    $(said)"; read -r _ l t _ <<< "$(said)"; [ "${t:-0}" -gt 81 ] && top=$t
  for q in "18 1 the end of its last line:380:165" "18 1 the gap below it:200:198" "18 1 the gap above it:200:72" "18 1 at its left:20:105" "18 1 far below:300:380" "18 1 other text:160:235" "18 1 the text itself:160:105" "20 3 beside a short line:350:435" "20 3 below the last text:120:480" "20 3 that text itself:100:435"; do
    k=${q%% *}; rest=${q#* }; rest=${rest#* }; IFS=: read -r name x y <<< "$rest"; X=$((left + x)) Y=$((top + y)); hands key $k wait 300; hands down $X $Y wait 200 drag $((X + 6)) $((Y + 1)) wait 60 drag $((X + 90)) $((Y + 6)) wait 250; mid=$(said | grep -o '\[.*\]' | head -1); hands up $((X + 90)) $((Y + 6)) wait 500; echo "    pressed $name: $(said | sed 's/^beside [-0-9]* [-0-9]* //; s/ b [0-9]*+.*//')"; hands key 53 wait 200; done
  shot "$which-beside"; case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-beside;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
