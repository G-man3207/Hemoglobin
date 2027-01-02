#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
cat > site/signin.html <<'PAGE'
<!doctype html><title>Sign in: not yet</title><button style="position: fixed; left: 40px; top: 200px; width: 200px; height: 60px" onclick="window.open('signer.html', 'signer', 'popup,width=460,height=520')">Sign in with another website</button><script>addEventListener('message', e => document.title = `Sign in: ${e.data}`)</script>
PAGE
cat > site/signer.html <<'PAGE'
<!doctype html><title>Signer</title><h1>Signer</h1><p id=p></p><script>p.textContent = `${innerWidth}x${innerHeight}`; document.title = `Signer ${innerWidth}x${innerHeight}`; setTimeout(() => { opener?.postMessage(opener ? 'done' : '', '*'); close() }, 6000)</script>
PAGE
cat > /tmp/onscreen.swift <<'Q'
import Cocoa
let who = CommandLine.arguments[1]
for w in (CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] ?? []) where (w["kCGWindowOwnerName"] as? String ?? "") == who && (w["kCGWindowLayer"] as? Int ?? 0) < 25 {
  let b = w["kCGWindowBounds"] as? [String: Double] ?? [:]; if (b["Height"] ?? 0) < 100 { continue }
  print("[\((w["kCGWindowName"] as? String ?? "").prefix(40)) \(Int(b["X"] ?? 0)),\(Int(b["Y"] ?? 0)) \(Int(b["Width"] ?? 0))x\(Int(b["Height"] ?? 0))]", terminator: " ") }
print("; in front: \(NSWorkspace.shared.frontmostApplication?.localizedName ?? "nobody")")
Q
swiftc -o /tmp/onscreen /tmp/onscreen.swift 2>&1 | grep error
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
for which in ${WHO:-trial chrome safari}; do echo "  $which"; see() { echo "    $1: $(/tmp/onscreen "$P" | cut -c1-260)"; shot "$which-$2"; }
  start() { case $which in chrome) [ -x "$C" ] || return; W='process "Google Chrome"'; P='Google Chrome'; ("$C" --user-data-dir=/tmp/c-full --no-first-run --no-default-browser-check --disable-search-engine-choice-screen http://127.0.0.1:8765/signin.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W='process "Safari"'; P=Safari; open -a Safari http://127.0.0.1:8765/signin.html; sleep 7;;
    *) W=$US; P=Hemoglobin; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 6; hands key 37 cmd wait 300 type http://127.0.0.1:8765/signin.html key 36 wait 1300;; esac
    events "set frontmost of $W to true" > /dev/null; events "set position of window 1 of $W to {60, 60}" > /dev/null; events "set size of window 1 of $W to {860, 600}" > /dev/null; sleep 0.8; hands key 3 cmd ctrl wait 3000; }
  stop() { case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-full;; safari) pkill -x Safari;; *) pkill -x hemo;; esac; sleep 2; }
  start; see 'the whole screen' 0; read -r bx by <<< "$([ $which = trial ] && echo '140 308' || echo '140 330')"; hands click $bx $by wait 2500; see 'the page opens a small window' 1-signer; sleep 6; see 'that closed itself' 2-after
  hands key 45 cmd wait 3000; see 'Command+N' 3-new; hands key 13 cmd wait 2500; see 'and Command+W there' 4-closed
  hands key 45 cmd shift wait 3500; see 'a private window' 5-private; hands key 13 cmd wait 2500; see 'and Command+W there' 6-closed
  open -a "$([ $which = trial ] && echo /tmp/m/Hemoglobin.app || echo "$P")" http://127.0.0.1:8765/second.html; sleep 3; see 'a link of another program' 7-link; hands key 13 cmd wait 1500; see 'and Command+W for that tab' 8-back
  hands key 13 cmd wait 2500; see 'Command+W for the last one' 9-last; stop; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
