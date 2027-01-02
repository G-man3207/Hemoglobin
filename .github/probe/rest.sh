#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/usage $P/usage.swift 2>&1 | grep error; cp $P/rest.html $P/film.mp4 site/; make_app; H=http://127.0.0.1:8765/rest.html; C='Google Chrome'; sysctl -n hw.ncpu machdep.cpu.brand_string | tr '\n' ' '; "/Applications/$C.app/Contents/MacOS/$C" --version; out/Hemoglobin.app/Contents/MacOS/hemo --version
both() { rm -rf "$HOME/Library/Application Support/hemo" /tmp/chrome-rest; (out/Hemoglobin.app/Contents/MacOS/hemo "$@" > /dev/null 2>&1 &); local back=(); for u in "$@"; do back=("$u" "${back[@]}"); done; open -na "$C" --args --user-data-dir=/tmp/chrome-rest --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "${back[@]}"; sleep 9
  for w in "hemo 10" "$C 520"; do who=${w% *}; events "tell (first process whose name is \"$who\" and background only is false) to set position of window 1 to {${w##* }, $([[ $scene = cover* ]] && echo 170 || echo 40)}" > /dev/null; events "tell (first process whose name is \"$who\" and background only is false) to set size of window 1 to {495, $([[ $scene = cover* ]] && echo 480 || echo 640)}" > /dev/null; done; }
for scene in ${SCENES:-quiet clock}; do
  echo "--- $scene"
  case $scene in
    empty) both;;
    twenty) l=(); for i in 1 2 3 4; do for k in news shop chat mail quiet; do l+=("$H?$k&$i"); done; done; both "${l[@]}" "$H?quiet&front"; hands wait 100;;
    behind:*) both "$H?${scene#*:}" "$H?quiet&front";;
    *:*) both "$H?${scene#*:}";;
    *) both "$H?$scene";;
  esac
  case $scene in
    minimize:*) for who in hemo "$C"; do events "tell (first process whose name is \"$who\" and background only is false) to set value of attribute \"AXMinimized\" of window 1 to true" > /dev/null; done;;
    cover:*) open -a TextEdit; sleep 2; events 'key code 45 using command down' > /dev/null; sleep 1; events 'tell process "TextEdit" to set position of window 1 to {0, 26}'; events 'tell process "TextEdit" to set size of window 1 to {1024, 742}';;
  esac
  sleep 2; for who in hemo "$C"; do echo "    $who shows: $(events "get name of every window of (first process whose name is \"$who\" and background only is false)" | cut -c1-120)"; done; shot "$(tr ':' '-' <<< $scene)"
  [ $scene = film ] && { hands click 250 300 wait 700 click 760 300 wait 700 click 760 300 wait 2500; for who in hemo "$C"; do echo "    $who shows: $(events "get name of every window of (first process whose name is \"$who\" and background only is false)" | cut -c1-80)"; done; }
  hands move 1 760; sleep ${WARM:-120}; /tmp/usage ${MEASURE:-60} hemo "$C"
  pkill -x TextEdit; pkill -x hemo; pkill -x "$C"; sleep 3; pkill -9 -x hemo; pkill -9 -f 'Google Chrome'; sleep 1
done
rm -rf out/Hemoglobin.app; true
