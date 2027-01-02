#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
cat > site/timers9.html <<'HTML'
<!doctype html><title>working</title><p>Timers</p><script>
const rest = ms => new Promise(r => setTimeout(r, ms)), at = (l, q) => l.sort((a, b) => a - b)[Math.floor(l.length * q)].toFixed(1)
const frames = async busy => { let n = 0; const from = performance.now(), id = busy && setInterval(() => {}, 4); await new Promise(r => { const f = () => performance.now() - from < 2000 ? (n++, requestAnimationFrame(f)) : r(); requestAnimationFrame(f) }); clearInterval(id); return Math.round(n / 2) }
;(async () => {
  await rest(1500)
  const out = []
  for (const ms of [1, 5, 16, 50, 200]) { const l = []; for (let i = 0; i < (ms > 100 ? 15 : 60); i++) { await rest(100); const t = performance.now(); await rest(ms); l.push(performance.now() - t) } out.push(`${ms}: ${at(l, .5)}/${at(l, .9)}`) }
  out.push(`frames ${await frames()}`, `with timers ${await frames(true)}`)
  document.title = out.join(' | ')
})()
</script>
HTML
for r in $(seq ${ROUNDS:-2}); do for which in ${WHO:-trial old chrome safari}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-t9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/timers9.html" > /dev/null 2>&1 < /dev/null) &;;
    safari) W1='process "Safari"'; open -a Safari "$U/timers9.html";;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/timers9.html";; esac
  sleep 6; events "set frontmost of $W1 to true" > /dev/null; for i in $(seq 60); do sleep 1; t=$(events "get name of window 1 of $W1" 2>&1); [[ "$t" == *frames* ]] && break; done
  echo "=== $which, round $r"; echo "  $t"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-t9;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done; done
rm -rf /tmp/m "$H"; true
