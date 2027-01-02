#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/words.html <<'PAGE'
<!doctype html><html lang=en><title>words</title><style>body { margin: 0; font: 20px/28px sans-serif } body > * { position: absolute; left: 60px; margin: 0; box-sizing: border-box; font: inherit }</style>
<p style="top: 40px">mountain</p><input value="river" style="top: 90px; width: 200px"><textarea style="top: 140px; width: 200px; height: 60px">forest</textarea><div contenteditable style="top: 220px; width: 200px">island</div><a href="#x" style="top: 270px">harbour</a><script>const say = () => document.title = `words ${Math.round(devicePixelRatio * 100)} ${innerWidth}`; say(); onresize = say</script>
PAGE
cat > /tmp/pops.swift <<'Q'
import Cocoa
for w in (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []) { let b = w["kCGWindowBounds"] as? [String: Double] ?? [:], o = w["kCGWindowOwnerName"] as? String ?? "", h = b["Height"] ?? 0, wd = b["Width"] ?? 0
  if ["Dock", "Window Server", "Control Center", "Finder", "Notification Center"].contains(o) || h < 20 || wd > 640 || wd < 40 { continue }; print("\(o) \(Int(b["X"] ?? 0)),\(Int(b["Y"] ?? 0)) \(Int(wd))x\(Int(h))", terminator: "; ") }
print("")
Q
swiftc -o /tmp/pops /tmp/pops.swift 2>&1 | grep error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
look() { local x=$1 y=$2 k; for k in 1 2; do hands move $((x - 9)) $((y + 5)) move $((x - 3)) $((y + 1)) move $x $y wait 700 key 2 cmd ctrl wait 2300; P=$(/tmp/pops); [ -n "$known" ] && break; read -r px py _ <<< "$(grep -oE '[0-9]+,[0-9]+ 416x432' <<< "$P" | head -1 | tr ',' ' ')"; [ -n "$px" ] || break; known=1; hands click $((px + 195)) $((py + 304)) wait 1500; shot "$T-continue"; hands click 780 600 wait 700; done
  echo "      $3 at $x $y: ${P:0:170}"; shot "$T-$4"; hands click 780 600 wait 700; [ -z "$(/tmp/pops)" ] || { hands key 53 wait 500; }; }
for which in ${WHO:-trial safari chrome}; do for how in top side full; do [[ $which = chrome || $which = safari ]] && [ $how != top ] && continue
  case $which in chrome) [ -x "$C" ] || continue; W='process "Google Chrome"'; top=$((30 + 87)); ("$C" --user-data-dir=/tmp/c-words --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/words.html > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; top=$((30 + 52)); open -a Safari http://127.0.0.1:8765/words.html; sleep 8;;
    *) W=$US; top=$((30 + 81)); D="$HOME/Library/Application Support/hemo"; rm -rf "$D" /tmp/m; mkdir -p "$D/default" /tmp/m; [ $how = side ] && echo 'side 240' > "$D/default/side" && top=38; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; open -a /tmp/m/Hemoglobin.app http://127.0.0.1:8765/words.html;; esac; known=; for i in $(seq 30); do events "get name of window 1 of $W" | grep -q words && break; sleep 0.5; done
  events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {5, 30}" > /dev/null; events "set size of window 1 of $W to {900, 640}" > /dev/null; sleep 0.8; left=5; [ $how = side ] && left=245; [ $how = full ] && { hands key 3 cmd ctrl wait 2800; left=0 top=81; }
  for z in 100 150; do [ $z = 150 ] && { for i in 1 2 3; do hands key 24 cmd wait 300; done; [ $which = safari ] || hands key 24 cmd wait 100 key 27 cmd; sleep 0.8; }; T="$which-$how-$z"; echo "    $which, $how, $z %: $(events "get name of window 1 of $W" | cut -c1-40)"; s=$([ $z = 150 ] && echo 150 || echo 100)
    look $((left + 90 * s / 100)) $((top + 54 * s / 100)) 'the page' page; look $((left + 85 * s / 100)) $((top + 105 * s / 100)) 'a field' field; look $((left + 85 * s / 100)) $((top + 156 * s / 100)) 'a text area' area; look $((left + 85 * s / 100)) $((top + 234 * s / 100)) 'an editable text' editable; look $((left + 90 * s / 100)) $((top + 284 * s / 100)) 'a link' link; done
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-words;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 2; done; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
