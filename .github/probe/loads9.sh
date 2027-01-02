#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
python3 - <<'PY'
kinds = ['<a href=y>Link {n}</a>', '<button>Button {n}</button>', '<label>Field {n} <input value=ab></label>', '<label><input type=checkbox> Box {n}</label>', '<details><summary>More {n}</summary>x</details>', '<div tabindex=0 role=listbox aria-label="List {n}" aria-activedescendant=o{n}><div role=option id=o{n} aria-selected=true>Option {n}</div></div>', '<table role=grid><tr><td tabindex=0>Cell {n}</table>', '<label>Kind {n} <select><option>Red<option>Blue</select></label>']
for i in range(24):
    k = kinds[i % 8].replace('{n}', str(i)); more = ''.join(f'<p>Line {j} of page {i} has some words.</p>' for j in range(3 + i % 5 * 8))
    open(f'site/m{i}.html', 'w').write(f'<!doctype html><html lang=en><meta charset=utf-8><title>page {i}</title><style>body {{ font: 18px sans-serif; padding: 60px 30px }}</style><p>Words of page {i}.</p><p><a href="m{(i + 5) % 24}.html">Link {i}</a></p>{more}')
    open(f'site/l{i}.html', 'w').write(f'<!doctype html><html lang=en><meta charset=utf-8><title>page {i}</title><style>body {{ font: 18px sans-serif; padding: 60px 30px }}</style><p>Words of page {i}.</p><p>{k}</p>{more}')
PY
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'; defaults write com.apple.HIToolbox AppleDictationAutoEnable -int 0
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
for which in ${WHO:-trial old chrome}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-l9 --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/l0.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W1='process "Safari"'; open -a Safari "$U/l0.html"; sleep 8;;
    *) z=$which; [ -f /tmp/$z.zip ] || z=trial; [ -f /tmp/$z.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$z.zip /tmp/m; : > /tmp/hemo-asked; (HEMO_VO=$which /tmp/m/Hemoglobin.app/Contents/MacOS/hemo "$U/l0.html" > /dev/null 2>&1 < /dev/null) & sleep 7;; esac
  tab=48; [ $which = safari ] && tab='48 alt'
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 900); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 12; osascript -e 'tell application "VoiceOver" to get content of last phrase' > /dev/null 2>&1; sleep 4; events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; }
  echo "=== $which"; events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; none=; bad=0; all=0
  for r in $(seq ${ROUNDS:-30}); do i=$((r * 5 % 24)); from=$(wc -l < /tmp/hemo-asked 2> /dev/null)
    if [ -n "$LINKS" ] && [ $r -gt 1 ]; then hands key 36 wait ${WAIT:-1800}
    elif [ -n "$AGAIN" ] && [ $r -gt 1 ]; then i=5; hands key 15 cmd wait ${WAIT:-1800}
    elif [ -n "$FRESH" ]; then [ $r -gt 1 ] && hands key 13 cmd wait 500; hands key 17 cmd wait 600 type "127.0.0.1:8765/l$i.html" key 36 wait ${WAIT:-1800}
    elif [ -n "$TYPED" ]; then hands key 37 cmd wait 350 type "127.0.0.1:8765/l$i.html" key 36 wait ${WAIT:-1800}
    else printf %s "$U/$([ -n "$LINKS" ] && echo m || echo l)$i.html" | pbcopy; hands key 37 cmd wait 350 key 9 cmd wait 250 key 36 wait ${WAIT:-1800}; fi
    [ -n "$CLICK" ] && hands click 700 620 wait 400
    t=$(osascript -l JavaScript $P/phrases.js 1.1 $tab 2>&1); at=$(osascript -e 'tell application "VoiceOver" to get text under cursor of vo cursor' 2>&1 | LC_ALL=C tr -c '\40-\176' ' ' | cut -c1-70); all=$((all + 1))
    [[ $t != nothing\ new* && $t =~ (Link|Button|Field|Box|More|List|Option|Cell|Kind)\ $i([^0-9]|$) || $at =~ (Link|Button|Field|Box|More|List|Option|Cell|Kind)\ $i([^0-9]|$) ]] || { bad=$((bad + 1)); echo "  $r page $i | $t | the cursor is at “$at”, lines$from to$(wc -l < /tmp/hemo-asked)" | cut -c1-300; }; [ $r -le 2 ] && echo "  ($r page $i | $t | at “$at”)" | cut -c1-260; done
  echo "  $which: silent $bad of $all"
  cp /tmp/hemo-asked "out/$which.asked" 2> /dev/null
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-l9;; safari) pkill -x Safari;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; osascript -e 'tell application "VoiceOver" to quit'; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
