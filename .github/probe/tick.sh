#!/bin/bash
. .github/mac-tools.sh; set +u; echo '<!doctype html><title>cookie</title><script>document.title = document.cookie || "none"; document.cookie = "seen=1; max-age=9999"</script>' > site/tick.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; [ "$OLD" = none ] || curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip
front() { events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
all() { echo "    $1: $(events "get name of every window of $US" | sed 's/ — Hemoglobin//g')"; }
tick() { hands key 50 cmd; local a; sleep 0.2; a=$(front); sleep 0.4; a="$a | $(front)"; sleep 0.9; echo "    Command+\`: $a | $(front)"; }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1500; }
for which in ${WHO:-old trial}; do [ -f /tmp/$which.zip ] || continue
  rm -rf "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open /tmp/m/Hemoglobin.app; sleep 5; echo "  $which"
  go http://127.0.0.1:8765/tick.html; hands key 15 cmd wait 1000; hands key 45 cmd shift wait 3500; go http://127.0.0.1:8765/tick.html; all 'a private one in front'; tick; tick; tick; tick; shot "$which-private"
  for menu in File Window; do events "tell $US to get {name, enabled} of every menu item of menu 1 of menu bar item \"$menu\" of menu bar 1" > /dev/null; done; all 'after the menus were read'; tick; tick; tick; tick; sleep 3; echo '    and 3 s later'; tick; tick
  for menu in Window; do events "click menu bar item \"$menu\" of menu bar 1 of $US" > /dev/null & sleep 1.5; shot "$which-menu"; hands key 53 wait 600; done; all 'after a menu was open'; tick; tick; tick; tick
  hands key 13 cmd wait 1500; hands key 45 cmd wait 2500; go http://127.0.0.1:8765/second.html; all 'two of the user'; tick; tick; tick; tick; shot "$which-two"; hands key 12 cmd wait 2000; pkill -x hemo; sleep 1
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
