#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/state.html <<'E'
<!doctype html><title>x</title><h1>state</h1><script>
const n = decodeURIComponent(location.search.slice(1)), known = document.cookie.includes('seen=1')
if (n === 'begin') document.cookie = 'seen=1; max-age=9999'
if (n === 'asks') setTimeout(() => alert('Your session ends'), 1500)
setInterval(() => document.title = `${n}: ${document.visibilityState}${document.hasFocus() ? ', has the keyboard' : ''}${known ? '' : ', unknown here'}`, 150)
</script>
E
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
windows() { events "get {name, value of attribute \"AXMinimized\"} of every window of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome//g'; }
go() { hands key 37 cmd wait 400 type "http://127.0.0.1:8765/state.html?$1" key 36 wait 1800; }
begin() {
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-states --no-first-run --no-default-browser-check --disable-search-engine-choice-screen about:blank > /dev/null 2>&1 < /dev/null) & sleep 8;; safari) W='process "Safari"'; app=Safari; open -a Safari; sleep 6;;
    *) W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 5;; esac
  events "set frontmost of $W to true" > /dev/null; sleep 0.5; [ "$(events "count windows of $W")" = 0 ] && hands key 45 cmd wait 2000; events "set position of window 1 of $W to {60, 60}" > /dev/null; events "set size of window 1 of $W to {820, 560}" > /dev/null; go begin; }
finish() { case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-states;; safari) hands key 53 wait 300 key 53; pkill Safari;; *) pkill -x hemo;; esac; pkill TextEdit; sleep 2; }
behind() { open -a TextEdit; sleep 2; }
link() { behind; open -a "$app" "http://127.0.0.1:8765/state.html?$1"; sleep ${2:-3}; echo "    $1: in front is $(events 'get name of first process whose frontmost is true'); windows: $(windows)"; shot "$which-$1"; }
for which in ${WHO:-old trial chrome safari}; do case $which in chrome|safari) ;; *) [ -f /tmp/$which.zip ] || continue;; esac; echo "  $which"
  begin; echo "    at first: $(windows)"; link covered; finish
  begin; events "set value of attribute \"AXMinimized\" of window 1 of $W to true" > /dev/null; sleep 1.5; link minimised; finish
  begin; hands key 4 cmd wait 1000; link hidden; finish
  begin; hands key 45 cmd wait 2000; go second; events "set value of attribute \"AXMinimized\" of window 1 of $W to true" > /dev/null; sleep 1.5; link one-of-two-minimised; finish
  begin; events "set value of attribute \"AXFullScreen\" of window 1 of $W to true" > /dev/null; sleep 3; link it-fills-the-screen 4; finish
  begin; open -a TextEdit; sleep 1; hands key 45 cmd wait 1000; events 'set value of attribute "AXFullScreen" of window 1 of process "TextEdit" to true' > /dev/null; sleep 3; link the-other-fills-the-screen 4; finish
  begin; go asks; sleep 2; link a-page-asks; finish
  begin; hands key 31 cmd wait 2500; link a-panel-is-open; finish
  begin; hands key 45 cmd shift wait 3000; events "perform action \"AXRaise\" of (first window of $W whose name contains \"begin\")" > /dev/null; sleep 0.7; hands key 13 cmd shift wait 1500; echo "    only a private one: $(windows)"; link only-a-private-one; finish
  begin; hands key 13 cmd shift wait 1500; echo "    without a window: $(windows)"; link without-a-window; finish
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
