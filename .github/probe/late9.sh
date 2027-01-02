#!/bin/bash
P=.github/probe; part() { [[ " ${LATE:-own ear repo tile contrast} " == *" $1 "* ]]; }; unset PARTS
part own && (. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; A=/tmp/m/Hemoglobin.app; os=mac$(sw_vers -productVersion | cut -d. -f1); rm -rf /tmp/m; mkdir -p /tmp/m; ditto -xk /tmp/trial.zip /tmp/m; echo "=== $($A/Contents/MacOS/hemo --version), $os"
  long="data:text/html,<title>Tea</title><h1>Tea</h1><p>$(printf 'a-very-long-address-%.0s' 1 2 3 4 5 6 7 8)"
  for place in side top; do for look in light dark; do events "tell appearance preferences to set dark mode to $([ $look = dark ] && echo true || echo false)" > /dev/null; rm -rf "$H"; mkdir -p "$H/default"; echo "$place 240" > "$H/default/side"; echo '900 620' > "$H/default/window"; open -a $A "$long"; sleep 6; events "set position of window 1 of $US to {40, 40}" > /dev/null; sleep 0.5
    hands key 17 cmd wait 1200; shot "$os-$place-$look-new-tab"; hands key 53 wait 600; hands key 37 cmd wait 1200; shot "$os-$place-$look-address"; hands key 53 wait 600
    events "click menu item \"Import Bookmarks…\" of menu \"File\" of menu bar 1 of $US" > /dev/null; sleep 2; shot "$os-$place-$look-import"; echo "  $place $look, Import Bookmarks: $(title 'the tab')"; hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; done; done
  events 'tell appearance preferences to set dark mode to false' > /dev/null; rm -rf /tmp/m "$H")
part ear && PARTS='plugin stale' bash $P/ear9.sh
part repo && WHAT=mac-window bash $P/repo9.sh
part tile && bash $P/tile9.sh
part contrast && PARTS=contrast bash $P/more9.sh
true
