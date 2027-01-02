#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/slowkeys.html <<'PAGE'
<!doctype html><html lang=en><title>slow</title><input id=i aria-label="the page's own" style="font-size: 20px; width: 400px"><script>
const q = location.search, wait = +(q.match(/\d+/)?.[0] ?? 0), takes = q.split('t')[1], last = []
const say = () => document.title = `heard ${last.join(' ')} [${i.value}]`
addEventListener('keydown', e => { if (!e.metaKey || e.key === 'Meta') return; const until = performance.now() + wait; while (performance.now() < until); last.push(e.key); if (takes === e.key) e.preventDefault(); say() })
i.oninput = say; i.focus(); say()
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.8}/Hemoglobin-macos-arm64.zip;; esac
is() { echo "$(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome.*//g'), in $(events "get description of value of attribute \"AXFocusedUIElement\" of $W" | sed 's/.*error.*/nobody that says so/' | cut -c1-40)"; }
for which in ${WHO:-old trial chrome}; do
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-slow --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; app=/tmp/m/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6;; esac
  events "set frontmost of $W to true" > /dev/null; echo "  $which"
  see() { open -a "$app" "http://127.0.0.1:8765/slowkeys.html?$1"; sleep 1.6; }
  for w in ${WAITS:-600 3000}; do for t in '' t; do echo "   a script of $w ms$([ -n "$t" ] && echo ', and the page has its own')"
    for k in '3 F' '37 L' '2 D' '35 P'; do set -- $k; own=$([ -n "$t" ] && echo "t$2" | tr 'FLDP' 'fldp')
      see "$w$own"; hands key $1 cmd wait $((w + 900)) type q wait 700; a=$(is); [ "$w$2" = 600F ] && shot "$which-slow-F$t"; hands key 53 wait 500 key 53 wait 500
      [ $2 = P ] && { echo "    Command+$2, q: $a"; continue; }
      see "$w$own"; hands key $1 cmd type q wait $((w + 1200)); echo "    Command+$2, q: $a | q at once: $(is)"; hands key 53 wait 400 key 53 wait 400; done; done; done
  see 3000; hands key 3 cmd wait 200 key 13 cmd wait 700; echo "    a busy page with Command+F in hand, and Command+W 0.2 s later: $(events "get name of window 1 of $W" | cut -c1-60)"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-slow;; *) pkill -x hemo;; esac; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
