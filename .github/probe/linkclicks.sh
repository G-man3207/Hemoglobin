#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/linkclicks.html <<'PAGE'
<!doctype html><html lang=en><title>links</title><body style="margin: 0"><a id=a href="second.html" style="position: absolute; left: 100px; top: 100px; width: 300px; height: 100px; background: #cde">a link</a><script>
const last = []; for (const type of ['click', 'auxclick', 'contextmenu']) addEventListener(type, e => { last.push(type + ' ' + ['ctrlKey', 'shiftKey', 'altKey', 'metaKey'].filter(k => e[k]).map(k => k.slice(0, -3)).join('+')); document.title = 'links ' + last.join(', ') })
</script>
PAGE
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-trial} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.8}/Hemoglobin-macos-arm64.zip;; esac
for which in ${WHO:-old trial chrome safari}; do
  start() { case $which in chrome) W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-links --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/linkclicks.html" > /dev/null 2>&1 < /dev/null) & sleep 8;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/linkclicks.html; sleep 6;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; hands key 37 cmd wait 300 type "http://127.0.0.1:8765/linkclicks.html" key 36 wait 1300;; esac
    events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {800, 600}" > /dev/null; events "set frontmost of $W to true" > /dev/null; sleep 0.7; }
  end() { case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-links;; safari) pkill Safari; sleep 1; rm -rf ~/Library/Safari/LastSession.plist "$HOME/Library/Saved Application State/com.apple.Safari.savedState";; *) pkill -x hemo;; esac; rm -f ~/Downloads/second*; sleep 1.5; }
  said() { echo "    $1: windows, the front one first: $(events "get name of every window of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome[^,]*//g'); in Downloads: $(ls ~/Downloads | tr '\n' ' ')"; }
  case $which in old|trial) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"
  for how in '' shift cmd 'cmd shift' alt ctrl 'cmd alt' 'shift alt'; do start; if [ -z "$how" ]; then hands click 250 270; else hands press 250 270 $how; fi; sleep 1.8; said "a click with ${how:-nothing}"; shot "$which-${how// /-}"
    hands key 48 ctrl wait 900; echo "      after Ctrl+Tab: $(events "get name of window 1 of $W" | cut -c1-60)"; end; done
  case $which in old|trial) for n in 1 2 3 4; do start; hands right 250 270 wait 700; for i in $(seq $n); do hands key 125 wait 60; done; [ $n = 1 ] && shot "$which-menu"; hands key 36 wait 1800; said "its menu, entry $n"; [ $n = 3 ] && shot "$which-private"; end; done;; esac
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
