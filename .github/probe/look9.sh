#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; REPO=$PWD; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; V=http://127.0.0.1:8766; os=mac$(sw_vers -productVersion | cut -d. -f1)
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; swiftc -o /tmp/set-looks $P/set-looks.swift 2>&1 | grep error; clang -fobjc-arc -framework Cocoa -Wno-objc-method-access -o /tmp/screen2 $P/screen2.m 2>&1 | grep error
mkdir -p /tmp/look/plugs; cp $P/look-site.py /tmp/look/site9.py; cp -R plugin/examples/* /tmp/look/plugs/; cat > /tmp/look/run.py <<'PY'
import http.server, socketserver, sys
sys.path.insert(0, '/tmp/look')
import site9
class Here(http.server.ThreadingHTTPServer):
    daemon_threads = True
    def server_bind(self): socketserver.TCPServer.server_bind(self); self.server_name, self.server_port = '127.0.0.1', 8766
Here(('127.0.0.1', 8766), site9.Site).serve_forever()
PY
python3 /tmp/look/run.py > /tmp/look/said 2>&1 & web=$!
rm -rf /tmp/m; mkdir /tmp/m; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; [ -n "$SDK" ] && { h=$A/Contents/MacOS/hemo; codesign -d --entitlements /tmp/rights.plist --xml $A 2> /dev/null; vtool -set-build-version macos 15.0 $SDK -replace -output /tmp/h $h && mv /tmp/h $h && chmod 755 $h; codesign --force --sign - --options runtime --entitlements /tmp/rights.plist $A 2>&1 | grep -v replacing; vtool -show-build $h | grep 'sdk\|minos'; }
echo "=== $($A/Contents/MacOS/hemo --version), $os"
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }; motion() { defaults write com.apple.universalaccess reduceMotion -bool $1; killall cfprefsd 2> /dev/null; sleep 1; }
boxes() { limit 15 /tmp/things all "$1" "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1; }
mid() { local b i; for i in 1 2 3 4; do b=$(boxes "$1" "$2" | awk '$3 > 0 { print int($1 + $3 / 2), int($2 + $4 / 2) }'); [ -n "$b" ] && break; sleep 0.4; done; echo "$b"; }
click() { local b=$(mid "$1" "$2"); if [ -n "$b" ]; then hands click $b wait ${3:-900}; else echo "    $cfg: NO $1 '$2'"; return 1; fi; }
right() { local b=$(mid "$1" "$2"); if [ -n "$b" ]; then hands right $b wait ${3:-900}; else echo "    $cfg: NO $1 '$2'"; return 1; fi; }
away() { hands move $((X + W - 60)) $((Y + T - 40)) wait 350; }; esc() { local i; for i in $(seq ${1:-1}); do hands key 53 wait 350; done; }; go() { hands key 37 cmd wait 350 type "$1" key 36 wait ${2:-1400}; }
look() { n=$((n + 1)); screencapture -C -x -R$((X - 10)),$((Y - 10)),$((W + 20)),$((T + 20)) "$REPO/out/$cfg-$(printf %02d $n)-$1.png"; }
size() { events "set position of window 1 of $US to {$X, $Y}" > /dev/null; events "set size of window 1 of $US to {$W, $T}" > /dev/null; sleep 0.7; }
part() { [[ " ${ONLY:-tabs sheets asks fields settings plugin private import more} " == *" $1 "* ]]; }
start() { rm -rf "$H"; mkdir -p "$H/default"; echo "$place 240" > "$H/default/side"; echo "$W $T" > "$H/default/window"
  printf '%s\n' '[Favourites]' "$V/news Harbour News" "$V/garden Allotment gardens in spring" '[Pinned]' "$V/trains Train times" '[Pinned/Kitchen]' "$V/food Vegetable stew with barley" '[Bookmark bar/Work]' "$V/tides Tide pools" "$V/code Pull requests" '[Bookmark bar]' "$V/music Night train" "$V/long A very long title" '[Bookmarks/Recipes/Soups]' "$V/food?2 Barley soup" '[Bookmarks]' > "$H/default/bookmarks"
  open -a $A "$V/tides"; sleep 6; for p in news code garden music; do open -a $A "$V/$p"; sleep 0.9; done; size; echo "  $cfg: the window is at $(place), less motion: $(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion'), more contrast: $(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.accessibilityDisplayShouldIncreaseContrast')"; tides; }
tides() { click AXRadioButton 'Tide pools of' 600 > /dev/null || hands key 18 cmd wait 500; }
tabs() { away; look tabs; local b=$(mid AXRadioButton Harbour); [ -n "$b" ] && hands move $b wait 700; look tab-hover; right AXRadioButton Pull && look tab-menu; esc; away
  hands key 17 cmd wait 900; look new-tab; hands type 'ti' wait 900; look address; hands key 125 wait 300; look address-down; esc 2; hands key 13 cmd wait 700
  hands key 0 cmd shift wait 900 type t wait 500; look find-a-tab; esc 2; }
sheets() { tides; click AXPopUpButton Menu && look menu; hands key 125 wait 200 key 125 wait 300; look menu-keys; esc; click AXPopUpButton 'About this site' && look site; esc; click AXCheckBox Bookmark 1000 || click AXButton Bookmark 1000; look star; hands key 36 wait 700; away; look starred
  hands key 16 cmd wait 1100; away; look history; right AXButton 'Harbour News' && look history-row; esc 2; hands key 31 cmd shift wait 1100; away; look bookmarks; right AXButton 'Barley soup' && look bookmarks-row; esc 2; hands key 3 cmd wait 600 type pool wait 700; look find; esc
  click AXStaticText file 700; look download-runs; sleep 4; away; look download-done; click AXPopUpButton Downloads 900 || click AXButton Downloads 900; look downloads; esc; }
asks() { tides; for a in where notes camera; do click AXButton $a 1200; look ask-$a; esc; click AXButton No 500 > /dev/null || esc; done; for a in alert confirm prompt; do click AXButton $a 1000; look $a; esc; done; }
fields() { tides; click AXPopUpButton 'Low tide' 900; look select; esc; local b=$(boxes AXColorWell ''); if [ -n "$b" ]; then read -r x y w h <<< "$b"; hands click $((x - 19)) $((y + h / 2)) wait 900; look date; esc; hands click $((x + w / 2)) $((y + h / 2)) wait 900; look colour; esc; else echo "    $cfg: NO colour"; limit 20 /tmp/things tree 40 | grep -i 'date\|colou\?r' | head -4; fi
  go $V/when 1500; b=$(boxes AXStaticText 'When does'); [ -n "$b" ] && { read -r x y w h <<< "$b"; hands click $((x + 40)) $((y + h + 28)) wait 900; look date-time; esc; } || echo "    $cfg: NO date and time"
  go $V/sign 1500; click AXTextField '' 300; hands type ada key 48 type secret99 key 36 wait 1800; away; look password; esc; click AXButton 'Not now' 500; }
settings() { hands key 43 cmd wait 1600; away; look settings; hands wheel 0 -500 wait 900; look settings-2; hands wheel 0 -500 wait 900; look settings-3; hands wheel 0 -500 wait 900; look settings-4; hands wheel 0 4000 wait 900; click AXButton Privacy 1000 && look settings-part
  click AXTextField 'Search settings' 400; hands type 'dark' wait 900; look settings-search; hands key 0 cmd wait 100 key 51 wait 600; b=$(mid AXCheckBox 'Bookmarks in a bar'); [ -n "$b" ] && { hands click $b wait 900; look settings-switch; } || echo "    $cfg: NO switch"; hands key 48 wait 200 key 48 wait 300; look settings-ring; hands key 13 cmd wait 700; away; look bookmark-bar; click AXPopUpButton Work 900 && look bar-folder; esc; hands key 11 cmd shift wait 700; }
plugin() { hands key 17 cmd wait 500; go "$V/plugs/notes/plugin.json" 1800; look plugin-offer; click AXStaticText 'Add to Hemoglobin' 1200; look plugin-asks; click AXButton Add 500; look plugin-ring; sleep 1.3; look plugin-added; click AXButton Open 1200; look panel; hands type 'buy green tea' wait 300 key 36 wait 600 type milk wait 300 key 36 wait 700; look panel-notes; esc
  go "$V/plugs/link-keys/plugin.json" 1800; click AXStaticText 'Add to Hemoglobin' 1200; look plugin-asks-2; click AXButton 'Read its files' 900; look plugin-files; click AXButton Add 1800; go $V/tides 1200; click AXPopUpButton Menu 900; look plugin-menu; esc; click AXPopUpButton Notes 1100 && look panel-page; esc
  hands key 43 cmd wait 1500; click AXButton Plugins 1000; look settings-plugins; click AXDisclosureTriangle 'What it may do' 700 || click AXButton 'What it may do' 700; look settings-may; click AXPopUpButton Change 800 || click AXButton Change 800; look settings-change; esc; hands key 13 cmd wait 700; hands key 13 cmd wait 700; }
private() { hands key 45 cmd shift wait 2500; size; away; look private; go $V/news 1500; away; look private-page; click AXPopUpButton Menu 800; look private-menu; esc; hands key 13 cmd shift wait 1500; }
import() { events "click menu item \"Import Bookmarks…\" of menu 1 of menu bar item 3 of menu bar 1 of $US" > /dev/null; sleep 2; look import; hands key 125 wait 300; look import-key; esc; hands key 13 cmd wait 700; }
more() { go http://127.0.0.1:9/none 1500; away; look error; if [ $place = side ]; then hands key 1 cmd shift wait 1100; away; look side-gone; hands move $((X + 2)) $((Y + 300)) wait 900; look side-peeks; away; hands key 1 cmd shift wait 1100; hands move $((X + 100)) $((Y + T - 120)) wait 500; click AXButton 'New space' 1000; look space-asks; hands type Work wait 300 key 36 wait 1200; away; look spaces; fi
  hands key 3 cmd ctrl wait 3500; hands move 900 700 wait 600; n=$((n + 1)); screencapture -C -x "$REPO/out/$cfg-$(printf %02d $n)-full.png"; click AXPopUpButton Menu 900; n=$((n + 1)); screencapture -C -x "$REPO/out/$cfg-$(printf %02d $n)-full-menu.png"; esc; hands key 3 cmd ctrl wait 3000; }
was=; for c in ${CONFIGS:-2:light:top:1100 2:dark:top:1100 2:light:side:1100 2:dark:side:1100}; do IFS=: read -r scale dark place W also <<< "$c"; T=${HIGH:-760}; [ "$W" -lt 700 ] && T=${HIGH:-700}; X=200; Y=80; cfg=$os-$scale-$dark-$place-$W${also:+-$also}${SDK:+-sdk}; n=0; echo "--- $cfg"
  [ "$scale" = "$was" ] || { [ -n "$screen" ] && { kill $screen; wait $screen 2> /dev/null; sleep 3; }; /tmp/screen2 1600 1000 $((scale - 1)) 0 0 main & screen=$!; sleep 6; /tmp/screen2; was=$scale; }
  events "tell appearance preferences to set dark mode to $([ $dark = dark ] && echo true || echo false)" > /dev/null; motion $([ "$also" = still ] && echo true || echo false); /tmp/set-looks contrast $([ "$also" = contrast ] && echo 1 || echo 0) > /dev/null; sleep 1.5
  start; for p in tabs sheets asks fields settings plugin private import more; do part $p && { $p; esc 2; }; done; hands key 12 cmd wait 1800; echo "  $n pictures, left after Command+Q: $(pgrep -x hemo | wc -l | tr -d ' ')"; pkill -x hemo; sleep 0.5; done
kill $web $screen 2> /dev/null; /tmp/set-looks contrast 0 > /dev/null; events 'tell appearance preferences to set dark mode to false' > /dev/null; ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m "$H" ~/Downloads/tides*; true
