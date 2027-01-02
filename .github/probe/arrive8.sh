#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
python3 - <<'PY'
fill = lambda what, n: ''.join(f'<p>{what} number {i}, of which there are many.</p>' for i in range(n))
page = lambda title, more: f'<!doctype html><html lang=en><title>{title}</title><h1>{title} and more</h1>{more}'
open('site/arrive.html', 'w').write(page('Tea', '<p><a href="#prices">To the prices</a></p><p><a href="#story">To the story</a></p><p>We sell fresh tea.</p>' + fill('First thing', 40) + '<h2 id=prices>Prices of tea</h2><p>Assam costs three.</p>' + fill('Second thing', 40) + '<p>Here <span id=story>the story begins</span> in a harbour.</p><p>Then came the rain.</p>' + fill('Third thing', 30)))
open('site/slow.html', 'w').write(page('Slow', '<p>The words are here.</p><img alt="A map" src="http://127.0.0.1:8766/slow.png"><p>And some behind the map.</p>' + fill('Slow thing', 40)))
open('site/before.html', 'w').write(page('Before', '<p><a href="arrive.html">The shop</a></p><p><a href="slow.html">The slow one</a></p>'))
open('site/other.html', 'w').write(page('Other', '<p>Something else.</p>' + fill('Other thing', 20)))
PY
python3 -c '
import http.server, time
class Slow(http.server.BaseHTTPRequestHandler):
    def do_GET(self): time.sleep(3); self.send_response(404); self.send_header("content-length", "0"); self.end_headers()
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer.address_family = 2
import socketserver
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = "127.0.0.1", 8766
Here(("127.0.0.1", 8766), Slow).serve_forever()' > /dev/null 2>&1 & slow=$!
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }; last() { vo 'get content of last phrase' | cut -c1-110; }
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
said() { local code=${1%% *} held=; for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do events "key code $code using {${held:2}}" > /dev/null; sleep 1.2; last; done; }
under() { vo 'tell vo cursor to get text under cursor' | cut -c1-90; }
into() { hands click 700 150 wait 900; said '125 ctrl alt shift' > /dev/null; said '115 ctrl alt' > /dev/null; }
hear() { sleep "${2:-1.5}"; echo "    $1: $(last) | at: $(under)"; sleep 3; echo "      later: $(last) | at: $(under)"; }
on() { echo "      on: $(said '124 ctrl alt' 2 | tr '\n' '|')"; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 3000; }
for which in ${WHO:-old trial chrome}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/before.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/before.html"; sleep 7;; esac
  echo "=== $which"; events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 200); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5
  for link in 1 2; do go "$U/arrive.html?$link"; into; said '37 ctrl alt cmd' $link > /dev/null; echo "  link $link into the page, at: $(under)"; events 'key code 49 using {control down, option down}' > /dev/null; hear pressed 2; on; done
  go "$U/before.html?a"; into; said '37 ctrl alt cmd' > /dev/null; echo "  a link to another page, at: $(under)"; events 'key code 49 using {control down, option down}' > /dev/null; hear pressed; on
  go "$U/before.html?b"; into; said '37 ctrl alt cmd' 2 > /dev/null; echo "  a link to a slow page, at: $(under)"; events 'key code 49 using {control down, option down}' > /dev/null; hear pressed; hear 'loaded' 1; on
  echo '  Reload'; hands key 15 cmd; hear pressed 2; on; echo '  Back'; hands key 33 cmd; hear pressed 2; on
  echo '  a new tab, and an address'; hands key 17 cmd wait 1200; echo "    $(last)"; hands type "$U/other.html" key 36; hear 'Return' 2; on; echo '  to the first tab and back'; hands key 48 ctrl; hear 'Control+Tab' 1; hands key 48 ctrl; hear 'again' 1; echo '  that tab closed'; hands key 13 cmd; hear 'Command+W' 1; on; shot "$which"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes $slow; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
