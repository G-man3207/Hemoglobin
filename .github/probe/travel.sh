#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/travel.html <<'E'
<!doctype html><meta charset=utf-8><title>travel</title><h1>travel</h1><script>
let theirs = '', w = new Worker(URL.createObjectURL(new Blob(['setInterval(() => postMessage(Intl.DateTimeFormat().resolvedOptions().timeZone + " " + new Date(1.8e12).getHours()), 300)'])))
w.onmessage = e => theirs = e.data
setInterval(() => { const d = new Date(1.8e12); document.title = `${location.search.slice(1)}: ${Intl.DateTimeFormat().resolvedOptions().timeZone} ${d.getHours()} h, ${d.getTimezoneOffset()} min, ${d.toString().slice(-28)}; a worker: ${theirs}` }, 200)
</script>
E
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
was=$(sudo systemsetup -gettimezone 2>/dev/null | sed 's/.*: //'); echo "  this Mac is in $was"
say() { echo "    $1: $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; }
for which in ${WHO:-old trial chrome safari}; do case $which in chrome|safari) ;; *) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"
  case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-travel --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/travel.html?first" > /dev/null 2>&1 < /dev/null) & sleep 10;; safari) W='process "Safari"'; open -a Safari "http://127.0.0.1:8765/travel.html?first"; sleep 8;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/travel.html?first" key 36 wait 2000;; esac
  events "set frontmost of $W to true" > /dev/null; say 'at home'
  sudo systemsetup -settimezone Asia/Tokyo > /dev/null 2>&1; for s in 1 3 10; do sleep $s; say "in Tokyo, $s s more"; done
  hands key 17 cmd wait 500 type "http://127.0.0.1:8765/travel.html?second" key 36 wait 2500; say 'a new tab'
  sudo systemsetup -settimezone America/New_York > /dev/null 2>&1; sleep 4; say 'in New York'; hands key 48 ctrl wait 1500; say 'and the first tab'
  sudo systemsetup -settimezone "$was" > /dev/null 2>&1; sleep 3; say 'at home again'; shot "$which"
  case $which in chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
