#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/period.html <<'PAGE'
<!doctype html><html lang=en><title>x</title><style>textarea, input, #e { position: absolute; left: 0; width: 500px; font: 20px/30px monospace; padding: 0; border: 1px solid }</style>
<textarea id=t style="top: 0; height: 60px"></textarea><input id=i style="top: 80px"><input id=s type=search style="top: 120px"><input id=u type=url style="top: 160px"><input id=m type=email style="top: 200px"><div id=e contenteditable style="top: 240px; height: 40px"></div><textarea id=n spellcheck=false style="top: 300px; height: 40px"></textarea><textarea id=o autocorrect=off style="top: 360px; height: 40px"></textarea>
<script>
t.focus(); let last = 0, gap = 0, types = []
const say = () => { const f = document.activeElement; document.title = `${f.id}|${(f.value ?? f.textContent).replaceAll('\n', '/').replaceAll(/[ \u00a0]/g, '_')}| ${gap} ms ${types.join(',')}` }
document.oninput = x => { types.push(x.inputType + (x.data === null ? '' : `(${x.data.replaceAll(/[ \u00a0]/g, '_')})`)); types = types.slice(-3); say() }
onkeydown = k => { if (k.key === ' ') { gap = Math.round(k.timeStamp - last); last = k.timeStamp } if (k.key === 'Backspace') types = []; setTimeout(say, 40) }; onfocusin = say; say()
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-safari chrome textedit}; do
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-period --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/period.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/period.html; sleep 8;;
    textedit) W='process "TextEdit"'; echo > /tmp/period.txt; open -a TextEdit /tmp/period.txt; sleep 4;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/period.html" key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; sleep 0.5; echo "  $which"
  text() { if [ $which = textedit ]; then events "get value of text area 1 of scroll area 1 of window 1 of $W" | tr ' ' _; else events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'; fi; }
  one() { hands key 0 cmd key 51 wait 150 "${@:2}" wait 350; echo "    $1: $(text)"; }
  if [ -n "$SIGNS" ]; then hands click 200 $([ $which = textedit ] && echo 280 || echo 130) wait 200
    for c in ']:30' '}:30 shift' '(:25 shift' '[:33' '{:33 shift' '_:27 shift' '&:26 shift' '+:24 shift' '=:24' '@:19 shift' '#:20 shift' '$:21 shift' '~:50 shift' '>:47 shift' '<:43 shift' '|:42 shift' 'backslash:42' 'three dots in one:41 alt' 'dash:27 alt' 'long dash:27 alt shift' 'closing quote:33 alt shift' 'opening quote:33 alt' 'guillemet:42 alt shift' 'euro:19 alt shift' 'degree:28 alt shift' 'aring:0 alt' 'bullet:28 alt' 'inverted ?:44 alt shift'; do one "behind ${c%%:*}" type one key ${c#*:} wait 40 key 49 wait 60 key 49 wait 60 type two; done
    one 'letter, Shift+space' type one key 49 shift wait 60 key 49 shift wait 60 type two; one 'letter, nbsp by Option' type one key 49 alt wait 60 key 49 alt wait 60 type two; one 'the word was selected and typed over' type one wait 60 key 123 alt shift wait 60 type tea key 49 wait 60 key 49 wait 60 type two
    case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-period;; safari) pkill Safari;; textedit) pkill TextEdit;; *) pkill -x hemo;; esac; sleep 2; continue; fi
  for ms in 50 150 250 350 450 550 650 750 850; do one "$ms ms" type one key 49 wait $ms key 49 wait 60 type two; done
  for c in '1:18' '):29 shift' '":39 shift' '!:18 shift' '?:44 shift' ',:43' ':41 shift' ';:41' '.:47' '-:27' '%:23 shift' '/:44' '*:28 shift' "':39"; do one "behind ${c%%:*}" type one key ${c#*:} wait 40 key 49 wait 60 key 49 wait 60 type two; done
  one 'three spaces' type one key 49 wait 60 key 49 wait 60 key 49 wait 60 type two; one 'nothing before' key 49 wait 60 key 49 wait 60 type two; one 'a new line before' type one key 36 wait 60 key 49 wait 60 key 49 wait 60 type two
  one 'the space bar held down' type one hold 49 700 wait 100 type two; one 'space, Backspace, space' type one key 49 wait 40 key 51 wait 40 key 49 wait 100 type two; one 'space, left, right, space' type one key 49 wait 30 key 123 wait 30 key 124 wait 30 key 49 wait 100 type two
  one 'one letter' type a key 49 wait 60 key 49 wait 60 type two; one 'and taken back by Command+Z' type one key 49 wait 60 key 49 wait 100 key 6 cmd; one 'and Backspace' type one key 49 wait 60 key 49 wait 100 key 51
  one 'behind a word that was there' type "one two" wait 60 key 123 alt wait 60 key 123 wait 60 key 49 wait 60 key 49
  [ $which = textedit ] || for f in i s u m e n o; do hands key 48 wait 200; one "field $f" type one key 49 wait 60 key 49 wait 60 type two; done
  shot "$which"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-period;; safari) pkill Safari;; textedit) pkill TextEdit;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
