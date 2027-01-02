#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/zoomed.html <<'PAGE'
<!doctype html><html lang=en><title>zoomed</title><style>body { margin: 0; height: 3000px; font: 16px/24px sans-serif } input { position: absolute; left: 60px; top: 460px; width: 260px; font: 20px sans-serif } p { position: absolute; left: 60px; top: 400px; margin: 0; font-size: 20px }</style><p>a mountain and a river</p><input id=i><script>scrollTo(0, 260); i.focus({ preventScroll: true })</script>
PAGE
cat > /tmp/others.swift <<'Q'
import Cocoa
for w in (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []) { let b = w["kCGWindowBounds"] as? [String: Double] ?? [:], o = w["kCGWindowOwnerName"] as? String ?? ""
  if ["Dock", "Window Server", "Control Center", "SystemUIServer", "Spotlight", "Finder", "Notification Center", "TextInputMenuAgent"].contains(o) && o != "TextInputMenuAgent" { continue }; if (b["Height"] ?? 0) < 20 || (b["Width"] ?? 0) > 700 { continue }
  print("\(o) \(Int(b["X"] ?? 0)),\(Int(b["Y"] ?? 0)) \(Int(b["Width"] ?? 0))x\(Int(b["Height"] ?? 0)) layer \(w["kCGWindowLayer"] ?? 0)", terminator: "; ") }
print("")
Q
swiftc -o /tmp/others /tmp/others.swift 2>&1 | grep error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
field() { events "get {position, size} of value of attribute \"AXFocusedUIElement\" of $W" | cut -c1-60; }
for which in ${WHO:-trial safari}; do for side in '' 'side 240'; do [[ $which = chrome || $which = safari ]] && [ -n "$side" ] && continue
  case $which in chrome) [ -x "$C" ] || continue; W='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-zoomed --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/zoomed.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; open -a Safari http://127.0.0.1:8765/zoomed.html; sleep 8;;
    *) W=$US; D="$HOME/Library/Application Support/hemo"; rm -rf "$D" /tmp/m; mkdir -p "$D/default" /tmp/m; [ -n "$side" ] && echo "$side" > "$D/default/side"; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/zoomed.html key 36 wait 1500;; esac
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {1000, 640}" > /dev/null; sleep 0.8; echo "  $which ${side:+with the tabs at the side}"; T="$which${side:+-side}"
  for z in 100 150 67; do hands key 29 cmd wait 500; case $z in 150) hands key 24 cmd wait 300 key 24 cmd wait 300 key 24 cmd wait 700;; 67) hands key 27 cmd wait 300 key 27 cmd wait 300 key 27 cmd wait 300 key 27 cmd wait 700;; esac
    hands key 0 cmd type 'hello' wait 400; f=$(field); events "click menu item \"Emoji & Symbols\" of menu 1 of menu bar item \"Edit\" of menu bar 1 of $W" > /dev/null 2>&1; sleep 2.5; echo "    after ${z}: the field $f; emoji: $(/tmp/others | cut -c1-200)"; shot "$T-$z-emoji"; hands key 53 wait 700
    read -r fx fy _ <<< "$(tr -d , <<< "$f")"; [[ $fx =~ ^[0-9]+$ ]] || continue; look() { hands move $1 $2 wait 400 key 2 cmd ctrl wait 2400; echo "      $3 at $1 $2 looked up: $(/tmp/others | cut -c1-200)"; shot "$T-$z-$4"; hands key 53 wait 700; }
    look $((fx + 60 * z / 100)) $((fy - 47 * z / 100)) 'a word of the page' page-word; look $((fx + 24 * z / 100)) $((fy + 13 * z / 100)) 'a word in the field' field-word; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-zoomed;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
