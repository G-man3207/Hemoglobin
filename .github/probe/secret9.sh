#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; J=com.apple.inputmethod.Kotoeri.RomajiTyping
cat > site/sign.html <<'PAGE'
<!doctype html><html lang=en><title>Sign in</title><style>body { margin: 0; font: 20px system-ui } input, textarea { position: absolute; left: 40px; width: 400px; height: 40px; font: 20px system-ui }</style>
<form action=after.html><input id=n name=n style="top: 20px" aria-label=Name><input id=p type=password style="top: 80px" aria-label=Password><button style="position: absolute; top: 140px; left: 40px">Sign in</button></form><textarea id=t style="top: 220px"></textarea>
<script>let last = ''; for (const k of ['compositionstart', 'compositionend']) t.addEventListener(k, e => last = k); setInterval(() => document.title = `Sign [${n.value}] [${p.value.length}] [${t.value}] ${last} ${document.activeElement.id}`, 100)</script>
PAGE
sed 's/Sign in</After</; s/Sign \[/After [/' site/sign.html > site/after.html
holder() { local p; p=$(ioreg -l -w 0 | grep -o 'kCGSSessionSecureInputPID"=[0-9]*' | head -1 | cut -d= -f2); [ -n "$p" ] && echo "$p $(ps -o command= -p "$p" | cut -c1-60)" || echo nobody; }
writes() { osascript -l JavaScript -e 'ObjC.import("Carbon"); ObjC.bindFunction("TISCopyCurrentKeyboardInputSource", ["id", []]); ObjC.bindFunction("TISGetInputSourceProperty", ["id", ["id", "id"]]); ObjC.unwrap($.TISGetInputSourceProperty($.TISCopyCurrentKeyboardInputSource(), $("TISPropertyInputSourceID")))' 2>&1 | tail -1; }
name() { sleep 0.3; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }; go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1500; }
start() { open -a $A "$U/${1:-after.html}"; sleep 5; events "set position of window 1 of $US to {20, 40}" > /dev/null; events "set size of window 1 of $US to {900, 600}" > /dev/null; sleep 0.6; }
secret() { hands click $(at 240 176) wait 300 type 'geheim' wait 400; echo "    in the password field: $(name), secret of: $(holder), writes $(writes)"; }
japanese() { hands click $(at 240 312) wait 500 key 0 cmd key 51 wait 200 type 'nihongo' wait 900; local n; n=$(name); echo "  $1: $([[ $n == *[日に本語ほん]* ]] && echo JAPANESE || echo 'LATIN LETTERS') | $n | secret of: $(holder), writes $(writes)"; hands key 36 wait 300 key 0 cmd key 51 wait 200; }
for w in ${WHO:-trial old}; do [ -f /tmp/$w.zip ] || continue; for round in $(seq ${TIMES:-2}); do rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; echo "=== $w $($A/Contents/MacOS/hemo --version), macOS $(sw_vers -productVersion), round $round"; start; hands writes $J wait 2500 > /dev/null; japanese 'to begin with'; japanese 'once more'
  go $U/sign.html; secret; hands key 36 wait 1800; japanese 'after a sign-in'; go $U/sign.html; secret; japanese 'a click from there into the text field'; secret; hands key 17 cmd wait 800; go $U/after.html; japanese 'after a new tab'; go $U/sign.html; secret
  events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; echo "    Finder in front: secret of: $(holder), writes $(writes)"; events "set frontmost of $US to true" > /dev/null; sleep 1; japanese 'after another program'; secret; hands key 12 cmd wait 2500; pkill -x hemo; echo "    after Command+Q: secret of: $(holder), writes $(writes)"; start; japanese 'after Command+Q in the password field, and a new start'
  go $U/sign.html; secret; pkill -9 -x hemo; sleep 2; echo "    after kill -9: secret of: $(holder), writes $(writes)"; start; japanese 'after kill -9 in the password field, and a new start'; shot "$w-$round"; hands writes com.apple.keylayout.ABC wait 500 > /dev/null; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; done
rm -rf /tmp/m "$H"; true
