#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
page() { echo "<!doctype html><html lang=en><meta charset=utf-8><title>$1</title><body style='padding: 90px 30px'>$2" > "site/a10-$1.html"; }
page three "<button onclick=\"alert('The first'); alert('The second'); document.title = 'got ' + prompt('Name', 'Ada')\">Ask</button>"
page one "<button onclick=\"alert('Your order is saved'); document.title = 'over'\">Save</button>"
page both "<button onclick=\"if (confirm('Delete it?')) alert('It is gone'); document.title = 'over'\">Delete</button>"
page leave "<label>Letter <textarea></textarea></label><script>addEventListener('beforeunload', e => e.preventDefault())</script>"
page calm "<button onclick=\"navigator.geolocation.getCurrentPosition(() => document.title = 'here', e => document.title = 'no: ' + e.code)\">Near me</button> <a href=x>Another way</a>"
python3 -c '
import http.server, socketserver
class Here(http.server.ThreadingHTTPServer):
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = "127.0.0.1", 8767
class Asks(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(401); self.send_header("www-authenticate", "Basic realm=\"Tea\""); self.send_header("content-type", "text/html"); d = b"<title>No</title><h1>No tea without a name</h1>"; self.send_header("content-length", str(len(d))); self.end_headers(); self.wfile.write(d)
    def log_message(self, *a): pass
Here(("127.0.0.1", 8767), Asks).serve_forever()' > /dev/null 2>&1 & signs=$!
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
defaults write com.apple.VoiceOver4/default SCRCategories_SCRCategorySystemWide_SCRSpeechComponentSettings_SCRSpeakHints -bool false; defaults write com.apple.VoiceOver4/default SCRSpeakHintsEnabled -bool false; defaults write com.apple.VoiceOver4/default SCRVerbosityHintsEnabled -bool false
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
swiftc -o /tmp/asks9 .github/probe/asks9.swift 2>&1 | grep error
go() { hands key 37 cmd wait 400 type "$1" key 36 wait 2300; }
to() { go "$U/a10-$1.html"; hands click 700 620 wait 500 key 48 wait 900; echo "# $1" >> "out/$which.marks"; }
press() { osascript -l JavaScript .github/probe/asks10.js "$@"; }
for which in ${WHO:-trial}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-a10 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/second.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/second.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 700); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; vo 'get content of last phrase' > /dev/null; sleep 4; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; }
  events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; echo "=== $which: $([ $which = chrome ] || /tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"
  (/tmp/asks9 "$(events "get unix id of $W1")" >> "out/$which.focus" 2>&1) & ear=$!
  for r in $(seq ${ROUNDS:-8}); do to three; press 1.6 "three $r, Space=49" "three $r, Return=36" "three $r, Return=36"; [ $r = 1 ] && shot "$which-prompt"; if [ $((r % 2)) = 0 ]; then hands type Oslo wait 300; fi; press 1.4 "three $r, the answer=36"; title "    the page"; done
  for r in 1 2 3; do to one; press 1.6 "one $r, Space=49" "one $r, Return=36"; done
  for r in 1 2 3; do to both; press 1.6 "both $r, Space=49" "both $r, Return=36" "both $r, Return=36"; done
  for r in 1 2; do go "$U/second.html"; hands key 37 cmd wait 400 type "http://127.0.0.1:8767/$r"; press 2.5 "sign-in $r, the address=36" "sign-in $r, Tab=48" "sign-in $r, Escape=53"; [ $r = 1 ] && shot "$which-sign-in"; done
  for r in 1 2; do to leave; hands type 'dear' wait 500 key 37 cmd wait 400 type "$U/second.html"; press 2 "leave $r, another address=36"; [ $r = 1 ] && shot "$which-leave"; press 1.6 "leave $r, Escape=53" "leave $r, Left=123"; title '    the page'; go "$U/second.html"; hands key 36 wait 900; done
  for r in 1 2; do to calm; press 2.5 "calm $r, Space=49" "calm $r, Tab, still in the page=48"; [ $r = 1 ] && shot "$which-calm"; press 1.6 "calm $r, F6=97" "calm $r, Tab=48" "calm $r, Escape=53"; title '    the page'; done
  kill $ear; case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-a10;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes $signs; vo quit; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; true
