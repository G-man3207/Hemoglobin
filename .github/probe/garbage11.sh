#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; U=http://127.0.0.1:8765/garbage11.html
cat > site/garbage11.html <<'PAGE'
<!doctype html><title>begins</title><script>
const MB = 2 ** 20, later = ms => new Promise(r => setTimeout(r, ms)), out = [], much = () => { const all = [1024, 1024, 900].map(n => new Uint8Array(n * MB)); let s = 0; for (const a of all) { a[0] = 1; s += a[0] + a.length } return s }
const first = n => { try { const a = new Uint8Array(n * MB); a[9] = 1; return a.length / MB } catch (e) { return e.message } }
onload = async () => {
  let n = 0, e = ''; for (; n < 20 && !e; n++) { try { const a = new Uint8Array(700 * MB).fill(1); if (!a[5]) throw 0 } catch (x) { e = x.message } await later(20) } out.push(`20 times 700 MB: ${n - !!e} ${e}`)
  for (const wait of [0, 100, 1000, 5000, 20000]) { try { much() } catch (x) { out.push(`3 GB once more after ${wait}: ${x.message}`); await later(wait); continue } await later(wait); out.push(`1.5 GB, ${wait} ms after 3 GB: ${first(1500)}`); await later(200) }
  document.title = 'all: ' + out.join(' | ') }
</script>
PAGE
for who in ${WHO:-chrome safari trial old}; do
  case $who in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-g --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U > /dev/null 2>&1 < /dev/null) & ;; safari) W='process "Safari"'; open -a Safari $U;;
    *) [ -f /tmp/$who.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$who.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U;; esac
  echo "=== $who"; for i in $(seq 110); do sleep 1; t=$(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//; s/ - Google Chrome//'); case $t in *all:*) break;; esac; done; echo "$t" | tr '|' '\n' | sed 's/^ */    /' | cut -c1-160
  case $who in chrome) pkill -f 'Google Chrome';; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done
rm -rf /tmp/m /tmp/c-g "$HOME/Library/Application Support/hemo"; true
