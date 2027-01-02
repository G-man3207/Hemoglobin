#!/bin/bash
. .github/mac-tools.sh; set +u; rm -rf "$HOME/Library/Application Support/hemo"; make_app; mkdir -p site
echo '<!doctype html><meta charset=utf-8><title>x</title><body style="height: 9000px; margin: 0; background: linear-gradient(#fee, #eef)"><h1 id=h></h1><textarea style="position: fixed; top: 100px"></textarea><script>const n = location.search.slice(1); h.textContent = "Page " + n; let k = 0; const say = () => document.title = `Page ${n} at ${Math.round(scrollY)}, up ${Math.round(performance.now() / 1000)} s`; addEventListener("scroll", say); setInterval(say, 500); say()</script>' > site/tall.html
now() { echo "  $1: $(pgrep -f -- 'hemo --page' | wc -l | tr -d ' ') pages; in front: $(events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'); macOS says (times, level) $(asked)"; }
press() { (while :; do sudo -n memory_pressure -S -l $1 > /dev/null 2>&1; done) & W=$!; }
stop() { kill $W 2>/dev/null; sudo -n pkill memory_pressure; wait $W 2>/dev/null; }
asked() { for i in 1 2 3 4 5 6 7 8 9 10; do sysctl -n kern.memorystatus_vm_pressure_level; sleep 0.2; done | sort | uniq -c | tr -s ' \n' ' '; }
open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 660}" > /dev/null
for n in 1 2 3 4 5; do [ $n = 1 ] || hands key 17 cmd wait 700; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/tall.html?$n" key 36 wait 1800; hands key 121 wait 500 key 121 wait 500; [ $n = 3 ] && hands click 100 200 wait 300 key 0 key 1 key 2 wait 400; done
now 'five tabs, words in the third'; sleep 26; now '26 s later'; shot 'before'
press warn; for i in 1 2; do sleep 8; now 'yellow'; done; stop; sleep 1
press critical; for i in 1 2 3 4 5 6 7 8 9 10; do sleep 2; now 'red'; done; stop; sleep 4; now 'over'; shot 'asleep'
for n in 1 2 3 4; do hands key $((17 + n)) cmd wait 2500; now "Command+$n"; done; shot 'awake'
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; rm -rf out/Hemoglobin.app; true
