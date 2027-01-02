#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; C='/Applications/Google Chrome.app'
clang -fobjc-arc -framework Cocoa -Wno-deprecated-declarations -o /tmp/spaces10 $P/spaces10.m 2>&1 | grep -A3 error; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cat > site/day.html <<'PAGE'
<!doctype html><title>Day</title><body style="font: 30px system-ui"><h1 id=h></h1><textarea id=t aria-label=Letter style="position: absolute; left: 0; top: 120px; width: 600px; height: 160px; font: 20px system-ui"></textarea><div style="height: 3000px"></div>
<script>const q = location.search.slice(1); h.textContent = q; let n = 0, from = Date.now(), late = 0, last = Date.now(); setInterval(() => { n++; late = Math.max(late, Date.now() - last); last = Date.now(); document.title = `Day ${q} [${t.value}] at ${Math.round(scrollY)}${q === 'counts' ? `, ${n} in ${Math.round((Date.now() - from) / 1000)} s, longest ${Math.round(late / 1000)} s, heard ${heard}` : ''}` }, 250)
let heard = 0; if (q === 'counts') new EventSource('http://127.0.0.1:8774/').onmessage = () => heard++</script>
PAGE
cat > /tmp/beats.py <<'PY'
import http.server, time
class B(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200); self.send_header('content-type', 'text/event-stream'); self.send_header('access-control-allow-origin', '*'); self.end_headers()
        try:
            while True: self.wfile.write(b'data: x\n\n'); self.wfile.flush(); time.sleep(1)
        except OSError: pass
    def log_message(self, *a): pass
class S(http.server.ThreadingHTTPServer): daemon_threads = True
S(('127.0.0.1', 8774), B).serve_forever()
PY
python3 /tmp/beats.py & beats=$!
defaults write -g AppleSpacesSwitchOnActivate -bool false; killall Dock; sleep 4; osascript -e 'tell application "Finder" to close every window' > /dev/null 2>&1
names() { case $w in safari) echo Safari;; chrome) echo 'Google Chrome';; *) echo Hemoglobin; echo hemo;; esac; }
seen() { echo "    $1"; (IFS=$'\n'; /tmp/spaces10 $(names)) | sed 's/ — Hemoglobin//; s/ - Google Chrome//'; }
up() { case $w in safari) W1='process "Safari"'; open -a Safari "$@";; chrome) W1='process "Google Chrome"'; open -a "$C" --args --user-data-dir=/tmp/c-to --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $last "$@";; *) W1=$US; open -a $A "$@";; esac; }
pids() { case $w in safari) pgrep -x Safari;; chrome) pgrep -f 'Google Chrome.app/Contents/MacOS/Google Chrome .*c-to' || pgrep -x 'Google Chrome';; *) pgrep -f -- '--cocoa';; esac | head -1; }
away() { case $w in safari) osascript -e 'quit app "Safari"';; chrome) osascript -e 'quit app "Google Chrome"';; *) events "set frontmost of $W1 to true" > /dev/null; sleep 0.5; hands key 12 cmd;; esac; for i in $(seq 80); do [ -z "$(pids)" ] && return; sleep 0.1; done; echo '    it is still there'; kill -9 $(pids); }
tab() { hands key 17 cmd wait 600 type "$1" key 36 wait 1800; }
new() { last=; case $w in
  safari) pkill -x Safari; sleep 1; rm -rf ~/Library/Safari/LastSession.plist ~/Library/Containers/com.apple.Safari/Data/Library/Safari/LastSession.plist; defaults write com.apple.Safari AlwaysRestoreSessionAtLaunch -bool $1; defaults write ~/Library/Containers/com.apple.Safari/Data/Library/Preferences/com.apple.Safari AlwaysRestoreSessionAtLaunch -bool $1 2> /dev/null;;
  chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-to; mkdir -p /tmp/c-to/Default; [ $1 = true ] && last=--restore-last-session;;
  *) pkill -x hemo; sleep 1; rm -rf /tmp/m "$H" ~/Library/Caches/hemo; mkdir -p /tmp/m "$H/default"; ditto -xk /tmp/$w.zip /tmp/m; [ $1 = true ] && echo on > "$H/default/reopens";; esac; }
left() { osascript -e 'tell application "System Events" to key code 123 using control down'; sleep 1.5; }; right() { osascript -e 'tell application "System Events" to key code 124 using control down'; sleep 1.5; }
click_in() { local x y w1 h1; read -r x y w1 h1 <<< "$(events "get {position, size} of window 1 of $W1" | tail -1 | tr -d ,)"; hands click $((x + $1)) $((y + $2)) wait 400; }
zoom() { osascript -e "tell application \"System Events\" to tell $W1 to click menu item \"Zoom\" of menu 1 of menu bar item \"Window\" of menu bar 1" > /dev/null 2>&1 || echo '    no Zoom in the menu'; sleep 2; }
later() { sudo systemsetup -setusingnetworktime off > /dev/null 2>&1; sudo launchctl bootout system/com.apple.timed 2> /dev/null; sudo date "$(date -v+20H +%m%d%H%M%Y.%S)" > /dev/null; sleep 1; echo "    the clock says $(date '+%A %H:%M')"; }
back() { sudo date "$(date -v-20H +%m%d%H%M%Y.%S)" > /dev/null; sleep 1; }
put() { events "set position of window 1 of $W1 to {$1, $2}" > /dev/null; events "set size of window 1 of $W1 to {$3, $4}" > /dev/null; sleep 1; }
second() { [ "$(/tmp/spaces10 | grep -c ', 2')" -gt 0 ] && return; open -a 'Mission Control'; sleep 2; hands move 500 10 wait 900 move 990 50 wait 900 click 990 50 wait 1200 key 53 wait 1200; shot desktops; }
echo '  the desktops before'; /tmp/spaces10; second; /tmp/spaces10
for w in ${WHO:-trial old safari chrome}; do case $w in safari) echo '=== warm'; open -a Safari; sleep 12; osascript -e 'quit app "Safari"'; sleep 2;; chrome) [ -d "$C" ] || continue;; *) [ -f /tmp/$w.zip ] || continue;; esac; echo "=== $w"
  for part in ${PARTS:-places click cut gone large fulls desktops full away keeps restart day sleep}; do case $part in
    places|away) echo "  $part"; new true; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; put 20 60 620 520; hands key 45 cmd wait 2000; tab "$U/day.html?three"; put 330 150 680 430; [ $part = away ] && { hands key 46 cmd wait 2000; }
      seen before; shot "$w-$part-before"; away; sleep 2; up; sleep 9; seen after; shot "$w-$part-after"; away;;
    click) echo "  $part"; new false; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; put 20 60 620 520; hands key 45 cmd wait 2000; tab "$U/day.html?three"; put 330 150 680 430; seen before; away; sleep 2; up; sleep 6; seen 'an empty one'; shot "$w-$part-start"
      case $w in safari) osascript -e 'tell application "System Events" to tell process "Safari" to click menu item "Reopen All Windows from Last Session" of menu 1 of menu bar item "History" of menu bar 1' > /dev/null;; chrome) hands key 17 cmd shift;;
        *) read -r x y _ <<< "$(/tmp/things tree 60 | grep -m1 'Reopen the last' | sed 's/.* at //; s/,/ /')"; hands move $((${x:-300} + 60)) $((${y:-330} + 12)) wait 200 click $((${x:-300} + 60)) $((${y:-330} + 12));; esac
      for k in 1 2 3 4; do sleep 0.15; shot "$w-$part-$k"; done; sleep 5; seen after; shot "$w-$part-after"; away;;
    cut) echo "  $part"; new true; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; put 20 60 620 520; hands key 45 cmd wait 2000; tab "$U/day.html?three"; put 330 150 680 430; away; sleep 2; up; sleep 9
      put 400 200 560 400; events "set position of window 2 of $W1 to {60, 90}" > /dev/null; sleep 13; seen before; case $w in safari) pkill -9 -x Safari;; chrome) pkill -9 -f 'Google Chrome';; *) pkill -9 -x hemo;; esac; sleep 2; up; sleep 9; seen after; shot "$w-$part-after"; away;;
    gone) case $w in safari|chrome) continue;; esac
      for how in large small; do echo "  $part: $how"; new true; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; put 20 60 620 520; hands key 45 cmd wait 2000; tab "$U/day.html?three"; put 330 150 680 430; away
        if [ $how = large ]; then LC_ALL=C perl -pi -e 's/680\.0 430\.0 at 330 150/980.0 930.0 at 3300 90/; s/620\.0 520\.0 at 20 60/980.0 930.0 at 999 9/' "$H/default/tabs"; echo '980 930 at 999 9' > "$H/default/window"
        else LC_ALL=C perl -pi -e 's/680\.0 430\.0 at 330 150/680.0 430.0 at 1500 90/; s/620\.0 520\.0 at 20 60/620.0 520.0 at 999 9/' "$H/default/tabs"; echo '620 520 at 999 9' > "$H/default/window"; fi
        echo "    the files now: $(cat "$H/default/window") | $(strings "$H/default/tabs" | grep ' at [0-9]* [0-9]' | tr '\n' '|')"; up; sleep 9; seen after; shot "$w-$part-$how-after"; away; done;;
    large) echo "  $part"; new true; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; put 20 60 620 520; hands key 45 cmd wait 2000; tab "$U/day.html?three"; put 330 150 680 430; zoom; seen before; shot "$w-$part-before"; away; sleep 2; up; sleep 9; seen after; shot "$w-$part-after"; zoom; seen 'smaller again'; away;;
    fulls) for how in both first; do echo "  $part: $how"; new true; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; hands key 3 ctrl cmd wait 3500; hands key 45 cmd wait 3500; tab "$U/day.html?three"; [ $how = both ] && hands key 3 ctrl cmd wait 3500; seen before; shot "$w-$part-$how-before"; away; sleep 2; left; left; left; up; sleep 12; seen after; shot "$w-$part-$how-after"; away; done; left; left; left;;
    keeps) echo '  keeps'; new false; defaults write -g NSQuitAlwaysKeepsWindows -bool true; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; hands key 45 cmd wait 2000; tab "$U/day.html?three"; seen before; away; sleep 2; up; sleep 9; seen after; shot "$w-keeps-after"; away; defaults delete -g NSQuitAlwaysKeepsWindows;;
    desktops|full) echo "  $part"; new true; left; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; right; events "set frontmost of $W1 to true" > /dev/null; sleep 1; right; hands key 45 cmd wait 2000; tab "$U/day.html?three"; tab "$U/day.html?four"; [ $part = full ] && { hands key 3 ctrl cmd wait 3500; }
      seen before; shot "$w-$part-before"; away; sleep 2; left; left; up; sleep 9; seen after; shot "$w-$part-after"; away;;
    restart) echo '  restart'; new false; defaults write com.apple.loginwindow TALLogoutSavesState -bool true; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; hands key 45 cmd wait 2000; tab "$U/day.html?three"; seen before; echo "    the Mac wants to restart: $(osascript -l JavaScript $P/byeby.js "$(pids)" rest 12)"; sleep 2; up; sleep 9; seen after; shot "$w-restart-after"; away;;
    day) echo '  the next day'; new true; up "$U/day.html?one"; sleep 7; read -r x y w1 h1 <<< "$(events "get {position, size} of window 1 of $W1" | tail -1 | tr -d ,)"; hands move $((x + 700)) $((y + 400)) wheel 0 -900 wait 900; tab "$U/day.html?two"; click_in 300 260; hands type 'not sent yet' wait 800; seen before; away; later; up; sleep 9; seen after; shot "$w-day-after"; hands key 18 cmd wait 1800; seen 'its first tab'; away; back
      case $w in safari|chrome) ;; *) new false; up "$U/day.html?one"; sleep 7; tab "$U/day.html?two"; away; later; up; sleep 7; shot "$w-day-start"; /tmp/things tree 60 | grep -i 'reopen\|Day ' | sort -u | head -5 | cut -c1-200; hands key 16 cmd wait 1800; shot "$w-day-history"; /tmp/things tree 90 | grep -i 'today\|yesterday' | head -3 | cut -c1-120; away; back;; esac;;
    sleep) echo '  the screen sleeps'; new false; up "$U/day.html?counts"; sleep 7; click_in 300 260; hands type 'a word' wait 500; seen before; pmset displaysleepnow; sleep 60; caffeinate -u -t 3; sleep 4; seen after; hands type ' more' wait 700; seen 'and typed on'; shot "$w-sleep"; away;; esac; done; new false; done
kill $beats; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m /tmp/c-to "$H"; defaults delete -g AppleSpacesSwitchOnActivate; true
