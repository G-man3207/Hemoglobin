#!/bin/bash
. .github/probe/lab6.sh
tells='<script>setInterval(() => { document.title = `Keys [${document.querySelector("input")?.value ?? "no field"}] ${document.hasFocus() ? "keyboard" : "none"} ${Math.round(scrollY)}` }, 100)</script>'
echo "<!doctype html><title>Keys</title><input autofocus><div style='height: 4000px'></div>$tells" > site/field.html; echo "<!doctype html><title>Keys</title><h1>To read</h1><div style='height: 4000px'></div>$tells" > site/read.html
for page in ${PAGES:-field read}; do echo "=== $page.html"; begin ~/Applications
  hands key 17 cmd wait 600; hands key 37 cmd wait 300 type "$U/$page.html" key 36 wait 1800; title '    before'
  update $page || continue; came $page; hands key 19 cmd wait 1200; title '    the page again'
  /tmp/things press AXPopUpButton Menu | tail -1; sleep 1; shot "$page-menu"; r=$(/tmp/things all AXMenuItem 'Restart with' | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); echo "    Restart is at [$r]"; [ -n "$r" ] || continue
  hands click $r wait 7000; asks; echo "    now $("$A/Contents/MacOS/hemo" --version), pages: $(ps -axo command | grep -c '[h]emo --page')"; for p in $(pgrep -f 'running/[0-9]*/hemo'); do echo "    its rank: $(sudo taskinfo $p 2> /dev/null | grep -E 'QoS time|eff role' | tr -s ' \t' ' ' | tr '\n' ' ')"; done; title '    after Restart'
  hands type 'abc' wait 700; title '    letters'; hands key 49 wait 900; title '    Space'; hands key 125 key 125 wait 700; title '    Down twice'; shot "$page-after"
  hands click $(at 300 400) wait 500 key 49 wait 900; title '    a click and Space'
  hands key 12 cmd wait 2500; pkill -x hemo; sleep 1; rm -rf "$H"; open -a "$A" "$U/$page.html"; sleep 6; title '    started by a link'; hands type 'def' wait 700; title '    letters'; hands key 49 wait 900; title '    Space'; shot "$page-link"
  hands key 12 cmd wait 2500; open "$A"; sleep 6; hands type "$U/$page.html?typed" key 36 wait 2500; title '    started empty, an address typed at once, Return'; hands key 49 wait 900; title '    Space'; shot "$page-empty"; hands key 12 cmd wait 2500; done
rm -rf "$H" $C ~/Applications/Hemoglobin.app; true
