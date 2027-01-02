#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
fill = lambda what, n: ''.join(f'<p>{what} number {i}, of which there are many.</p>' for i in range(n))
page = lambda title, more: f'<!doctype html><html lang=en><title>{title}</title>{more}'
open('site/arrive.html', 'w').write(page('Tea', '<header><nav><ul><li><a href="#prices">To the prices</a><li><a href="other.html">Other</a></ul></nav></header><main><h1>Tea and more</h1><p>We sell fresh tea.</p>' + fill('First thing', 40) + '<h2 id=prices>Prices of tea</h2><p>Assam costs three.</p></main>'))
open('site/slow.html', 'w').write(page('Slow', '<h1>Slow and more</h1><p>The words are here.</p><img alt="A map" src="http://127.0.0.1:8766/slow.png"><p>And some behind the map.</p>' + fill('Slow thing', 40)))
open('site/app.html', 'w').write(page('App', '<div id=root></div><script>setTimeout(() => root.innerHTML = "<nav><ul><li>• <a href=x>One</a></ul></nav><h1>App and more</h1><p>Words of the app.</p>", 900); setTimeout(() => root.querySelector("p").textContent = "Newer words.", 5000)</script>'))
open('site/before.html', 'w').write(page('Before', '<h1>Before</h1><p><a href="arrive.html">The shop</a></p><p><a href="slow.html">The slow one</a></p><p><a href="field.html">The field</a></p><p><a href="arrive.html#prices">The prices</a></p><p><a href="app.html">The app</a></p>'))
open('site/other.html', 'w').write(page('Other', '<h1>Other and more</h1><p>Something else.</p>' + fill('Other thing', 20)))
open('site/field.html', 'w').write(page('Field', '<h1>Field and more</h1><p><label>Your name <input autofocus></label></p>'))
PY
python3 -c '
import http.server, socketserver, time
class Slow(http.server.BaseHTTPRequestHandler):
    def do_GET(self): time.sleep(3); self.send_response(404); self.send_header("content-length", "0"); self.end_headers()
    def log_message(self, *a): pass
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = "127.0.0.1", 8766
Here(("127.0.0.1", 8766), Slow).serve_forever()' > /dev/null 2>&1 & slow=$!
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-110; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do events "key code $code using {${held:2}}" > /dev/null; sleep 1.2; last; done; }
under() { vo 'tell vo cursor to get text under cursor' | cut -c1-80; }
into() { hands click 700 150 wait 900; said '125 ctrl alt shift' > /dev/null; said '115 ctrl alt' > /dev/null; }
hear() { sleep "${2:-1.5}"; echo "    $1: $(last) | at: $(under)"; sleep 2.5; echo "      later: $(last) | at: $(under)"; }
on() { echo "      on: $(said '124 ctrl alt' 3 | tr '\n' '|')"; }
press() { hands key 37 cmd wait 300 type "$U/before.html?$1" key 36 wait 3000; into; said '37 ctrl alt cmd' $1 > /dev/null; echo "  link $1, at: $(under)"; events 'key code 49 using {control down, option down}' > /dev/null; }
rm -rf /tmp/m /tmp/o; mkdir /tmp/m /tmp/o; ditto -xk /tmp/trial.zip /tmp/m; [ -f /tmp/old.zip ] && ditto -xk /tmp/old.zip /tmp/o
for which in ${WAYS:-chrome e l k ql qk}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/before.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) W1=$US; rm -rf "$H"; (HEMO_VO=$which /tmp/$([ $which = old ] && echo o || echo m)/Hemoglobin.app/Contents/MacOS/hemo "$U/before.html" > /dev/null 2>&1 < /dev/null) & sleep 7;; esac
  echo "=== $which"; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 240); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  press 1; hear 'to another page'; on; echo "      Tab: $(hands key 48 wait 900; last) | at: $(under)"
  press 2; hear 'to a slow one'; hear 'once loaded' 1; on
  hands key 15 cmd; hear 'Reload' 2; hands key 33 cmd; hear 'Back' 2; press 3; hear 'to a page with a field'
  press 4; hear 'to a chapter of another page'; on; press 5; hear 'to a page that a script writes' 2.5; on
  hands key 37 cmd wait 300 type "$U/slow.html?in" key 36 wait 1500; echo "    a slow page, and on at once: $(said '124 ctrl alt' 2 | tr '\n' '|')"; hear 'once loaded' 1.5
  hands key 17 cmd wait 1500; echo "    a new tab: $(last) | at: $(under)"; hands type "$U/other.html" key 36; hear 'its address, Return' 2; on
  hands key 48 ctrl; hear 'Control+Tab' 1; hands key 48 ctrl; hear 'and back' 1; hands key 13 cmd; hear 'that tab closed' 1
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes $slow; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
