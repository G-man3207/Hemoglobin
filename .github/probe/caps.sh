#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; P=$PWD/.github/probe
cc -O1 -fobjc-arc -w -framework Foundation -framework IOKit -framework ApplicationServices -o /tmp/caps $P/caps.m 2>&1 | grep -A3 error; /tmp/caps is
cat > site/caps.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>caps</title><style>body { margin: 0; font: 16px sans-serif } input { position: absolute; left: 20px; box-sizing: border-box } a { position: absolute; left: 400px; top: 20px; font-size: 20px }</style>
<input id=a type=password style="top: 20px"><input id=b type=password style="top: 60px; width: 300px; height: 44px; font-size: 20px; padding: 0 12px; border: 2px solid #888; border-radius: 10px"><input id=c type=password style="top: 120px; width: 300px; height: 40px; background: #222; color: #fff; border: 0"><input id=d type=password dir=rtl style="top: 180px; width: 300px"><input id=e type=text style="top: 220px; width: 300px"><input id=f type=password style="top: 260px; width: 60px"><a href=second.html id=l>a link</a>
<script>onkeydown = k => { if (k.ctrlKey && /^[1-6]$/.test(k.key)) { k.preventDefault(); const x = document.querySelectorAll('input')[k.key - 1]; x.value = ''; x.focus() } }
const say = x => document.title = `caps ${x.key ?? x.type} ${x.getModifierState?.('CapsLock')} ${document.activeElement.id} ${document.activeElement.clientWidth}/${document.activeElement.scrollWidth}`; addEventListener('keydown', say); addEventListener('keyup', say); addEventListener('mousedown', say)</script>
PAGE
echo '<!doctype html><title>Third</title>third' > site/third.html
for which in ${WHO:-safari chrome trial}; do case $which in safari|chrome) ;; *) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"; /tmp/caps off
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-caps --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/caps.html" > /dev/null 2>&1 < /dev/null) & sleep 10; top=87;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/caps.html; sleep 8; top=52;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/caps.html" key 36 wait 1500; top=81;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {0, 25}" > /dev/null; events "set size of window 1 of $W to {900, 660}" > /dev/null; sleep 1
  now() { sleep 0.3; echo "    $1: $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; }
  hands click 760 500 wait 300 key 18 ctrl wait 400; shot "caps-$which-off"; /tmp/caps on; sleep 0.6; now 'on, nothing typed since'; shot "caps-$which-on"; hands key 0 key 1 key 2 wait 400; now 'three letters'; shot "caps-$which-a"
  for k in 19:b 20:c 21:d 23:e 22:f; do hands key ${k%%:*} ctrl wait 300 key 0 key 1 key 2 wait 400; now "${k##*:}"; shot "caps-$which-${k##*:}"; done
  hands key 19 ctrl wait 300; for i in 1 2 3 4 5 6 7 8; do hands key 0 key 1 key 2 key 3 key 5; done; now 'a long one'; shot "caps-$which-long"; hands click 760 500 wait 500; now 'and nothing has the keyboard'; shot "caps-$which-left"
  /tmp/caps off; hands key 19 ctrl wait 300 key 0 wait 400; now 'off again'; shot "caps-$which-off-again"
  case $which in *) hands key 17 cmd wait 900 key 37 cmd wait 300 type "http://127.0.0.1:8765/third.html" key 36 wait 2500; now 'a second tab'; hands key 13 cmd wait 1200; now 'closed it'; hands key 6 cmd wait 2500; now 'after Command+Z'; hands key 17 cmd shift wait 2500; now 'after Shift+Command+T';; esac; shot "caps-$which-tabs"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-caps;; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; /tmp/caps off; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
