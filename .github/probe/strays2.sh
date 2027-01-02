#!/bin/bash
. .github/mac-tools.sh; set +u
strings hemo | grep -q 'OF ANOTHER WINDOW' && touch /tmp/noting; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1200}; }
count() { events "count of windows of $US"; }
begin() { if [ -f /tmp/noting ]; then ($A/Contents/MacOS/hemo 2>> /tmp/noted.txt &); sleep 4; events "set frontmost of $US to true" > /dev/null; else open $A; sleep 4; fi; events "set position of window 1 of $US to {120, 60}" > /dev/null; events "set size of window 1 of $US to {560, 480}" > /dev/null; go http://127.0.0.1:8765/second.html; hands key 17 cmd wait 500; go http://127.0.0.1:8765/cookie.html; hands key 3 cmd ctrl wait 2500; }
end() { hands key 12 cmd wait 2500; pkill hemo; rm -rf "$HOME/Library/Application Support/hemo"; }
echo '<!doctype html><title>Other</title><script>document.title = document.cookie || "no cookie"</script>' > site/cookie.html
begin; echo "  windows at the start: $(count)"; bad=0; clicks=0; T=$((SECONDS + ${FOR:-600}))
old=$(( $(sw_vers -productVersion | cut -d. -f1) < 26 )); low=$((old ? 42 : 48))
while [ $SECONDS -lt $T ]; do
  away=$((RANDOM % 5 * 350 + 100)); pause=$((RANDOM % 3 * 250 + 120))
  hands move 500 60 move 500 6 move 500 1 move 500 0 wait 1200 click 120 $low wait 500 click 500 $((low + 40)) wait 400 key 53 move 500 400 wait $away click 330 18 wait $pause click 120 18 wait $pause; clicks=$((clicks + 4)); n=$(count)
  if [ "$n" != 1 ]; then bad=$((bad + 1)); echo "  after $clicks clicks (away $away, pause $pause): windows: $n, $(events "get {name, position} of every window of $US" | cut -c1-200)"; [ $bad -lt 6 ] && shot "stray-$bad"; [ -f /tmp/noted.txt ] && tail -16 /tmp/noted.txt | cut -c1-240; end; begin; [ $bad -ge 12 ] && break; fi
done
echo "  $bad of $clicks clicks threw a tab out"; end; [ -f /tmp/noted.txt ] && { echo "  events: $(grep -c "^mouse" /tmp/noted.txt), of another window: $(grep -c "ANOTHER" /tmp/noted.txt)"; grep "ANOTHER" /tmp/noted.txt | cut -c1-220 | sort | uniq -c | sort -rn | head -12; cp /tmp/noted.txt out/noted.txt; }; rm -rf out/Hemoglobin.app; true
