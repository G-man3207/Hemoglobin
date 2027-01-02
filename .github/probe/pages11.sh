#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; U=http://127.0.0.1:8765/pages11.html
python3 - <<'PY'
import os
highs = list(map(int, os.environ.get('HIGHS', '40 60 100 160 200 280 319 320 321 360 480').split()))
open('site/pages11.html', 'w').write('<!doctype html><title>w</title><style>body { margin: 0; height: 9000px } div { position: absolute; left: 20px; top: 20px; width: 300px; overflow: auto; background: #def } p { height: 6000px; margin: 0 }</style><div id=b tabindex=0><p></div><script>'
 f'const highs = {highs}; const show = () => {{ const h = +location.search.slice(1); b.style.display = h ? "" : "none"; if (h) b.style.height = h + "px"; b.scrollTo(0, 0); scrollTo(0, 0) }}; let i = -1; onkeydown = e => {{ if (e.key === "n") i++; if (e.key === "n" || e.key === "r") {{ history.replaceState(0, "", "?" + (highs[i] ?? "")); show() }} }}; show(); setInterval(() => {{ const h = +location.search.slice(1); document.title = h ? `box ${{h}} went ${{+b.scrollTop.toFixed(2)}} left ${{+(h - b.scrollTop).toFixed(2)}}.` : `page ${{innerHeight}} went ${{+scrollY.toFixed(2)}} left ${{+(innerHeight - scrollY).toFixed(2)}}.` }}, 100)</script>')
PY
for who in ${WHO:-chrome safari trial}; do
  case $who in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-p --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari $U; sleep 9;;
    *) [ -f /tmp/$who.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$who.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U; sleep 7;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {20, 40}" > /dev/null; events "set size of window 1 of $W to {900, 690}" > /dev/null; sleep 1; name() { sleep 1; events "get name of window 1 of $W" | grep -oE '(box|page) [0-9]+ went [-0-9.]+ left [-0-9.]+' | sed 's/\.$//'; }
  echo "=== $who"; for h in '' ${HIGHS:-40 60 100 160 200 280 319 320 321 360 480}; do for key in '121 Page_Down' '49 Space' '125 Option+Down'; do set -- $key
    hands click 700 400 wait 200; [ -z "$h" ] || [ $1 != 121 ] && hands key 15 wait 200 || hands key 45 wait 200; if [ -n "$h" ]; then hands click 100 $((${TOP:-150} + 5)) wait 300; else hands click 700 400 wait 300; fi
    [ $1 = 125 ] && hands key 125 alt || hands key $1; echo "    $2: $(name)"; done; done; shot "pages-$who"
  case $who in chrome) pkill -f 'Google Chrome'; sleep 1;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1; done
rm -rf /tmp/m /tmp/c-p "$HOME/Library/Application Support/hemo"; true
