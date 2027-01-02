#!/bin/bash
. .github/mac-tools.sh; set +u
cat > site/listkeys.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><style>body > * { position: absolute; left: 40px; width: 200px; height: 34px; font-size: 16px }</style>
<select style="top: 40px"><option>one<option>two<option>three<option>four</select><input type=date style="top: 100px"><input list=l style="top: 160px"><datalist id=l><option>alpha<option>beta</datalist><input type=color style="top: 220px"><p style="top: 280px">nothing</p>
<script>const n = +(sessionStorage.n ?? 0) + 1; sessionStorage.n = n; document.title = `loaded ${n}`</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.7.0}/Hemoglobin-macos-arm64.zip;; esac
W=$US; ms() { perl -MTime::HiRes=time -e 'printf "%d", time * 1000'; }
has() { events "get description of value of attribute \"AXFocusedUIElement\" of $W" | sed 's/.*error.*/nobody/' | cut -c1-30; }
says() { events "get value of value of attribute \"AXFocusedUIElement\" of $W" | cut -c1-40; }
name() { events "get name of window 1 of $W" | sed 's/ — Hemoglobin//'; }
until_is() { local t0=$(ms) i; for i in $(seq 45); do [[ "$($1)" == *"$2"* ]] && break; sleep 0.15; done; [ $i = 45 ] && echo "NEVER in $(($(ms) - t0)) ms" || echo "$(($(ms) - t0)) ms"; }
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; echo "  $which"
  hands key 37 cmd wait 300 type "http://127.0.0.1:8765/listkeys.html" key 36 wait 1500; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 640}" > /dev/null; sleep 0.8; O=$((30 + 81))
  while read -r y what <&3; do hands click 230 $((O + y + 17)) wait 900; [ "$what" = 'an open select' ] && shot "$which-select"
    hands key 37 cmd type q; a=$(until_is has Address); a="$a, it says \"$(says)\""; hands key 53 wait 300 key 53 wait 300 click 600 $((O + 400)) wait 400
    hands click 230 $((O + y + 17)) wait 900; hands key 3 cmd type q; b=$(until_is has Find); b="$b, it says \"$(says)\""; hands key 53 wait 300 key 53 wait 300 click 600 $((O + 400)) wait 400
    hands click 230 $((O + y + 17)) wait 900; was=$(name); hands key 15 cmd; t0=$(ms); for i in $(seq 45); do [ "$(name)" != "$was" ] && break; sleep 0.15; done; echo "    $what: Command+L $a | Command+F $b | Command+R $(($(ms) - t0)) ms, $was -> $(name)"; hands key 53 wait 500 click 600 $((O + 400)) wait 400
  done 3<<< '280 nothing open
40 an open select
100 a date
160 a field with suggestions
220 a colour'
  hands key 12 cmd wait 2000; pkill -x hemo; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
