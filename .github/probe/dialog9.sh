#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
cat > site/around.html <<'PAGE'
<!doctype html><html lang=en><meta charset=utf-8><title>What is around a box</title><h1>What is around a box</h1><p id=row></p>
<div id=div></div><main id=main></main><div id=group role=group></div><div id=named role=region aria-label="Kitchen"></div><dialog id=real aria-label="A note"><form method=dialog><label>Note: <input id=words></label> <button>Done</button></form></dialog>
<script>for (const [name, around, form] of [['Body', document.body, 0], ['Div', div, 0], ['Main', main, 0], ['Group', group, 0], ['Region', named, 0], ['Form', document.body, 1]]) { const b = document.createElement('button'); b.textContent = name; row.append(b, ' ')
  b.onclick = () => { const d = document.createElement('section'); d.setAttribute('role', 'dialog'); d.setAttribute('aria-labelledby', 't'); d.setAttribute('aria-describedby', 'f'); d.style = 'position:fixed;inset:60px;background:#fff;border:1px solid'; d.innerHTML = '<b id=t>Delete ' + name.toLowerCase() + '?</b><p id=f>It is gone for good then.</p>' + (form ? '<p><label>Why: <input id=why></label></p>' : '') + '<button id=no>No</button> <button>Delete it</button>'
    const end = () => { d.remove(); b.focus() }; d.onkeydown = e => { if (e.key === 'Escape') end() }; around.append(d); d.querySelector('#no').onclick = end; d.querySelector(form ? '#why' : '#no').focus() } }
const r = document.createElement('button'); r.textContent = 'Real'; r.onclick = () => real.showModal(); row.append(r)</script></html>
PAGE
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done; defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES; defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 164 '{ enabled = 0; }'
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'; press() { osascript -l JavaScript $P/asks10.js "$@"; }
pkill -9 -x VoiceOver; sleep 3; for which in ${WHO:-trial chrome}; do case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-di --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/around.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app "$U/around.html"; sleep 7;; esac
  events "set position of window 1 of $W1 to {5, 30}" > /dev/null; events "set size of window 1 of $W1 to {1000, 700}" > /dev/null
  pgrep -x VoiceOver > /dev/null || { /System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 & (for i in $(seq 400); do events 'tell process "UserNotificationCenter" to click button "Allow" of window 1' > /dev/null; sleep 2.5; done) & yes=$!; sleep 14; osascript -e 'tell application "VoiceOver" to get content of last phrase' > /dev/null 2>&1; sleep 3; }
  echo "=== $which"; events "set frontmost of $W1 to true" > /dev/null; sleep 1.5; hands click 500 450 wait 600
  for b in Body Div Main Group Region Form; do press 1.2 "Tab to $b=48" | tail -1; press 3.5 "  $b, Space=49"; press 1.8 '  Tab=48' '  Tab=48'; press 1.8 '  Escape=53'; done; press 1.2 'Tab to Real=48'; press 3.5 '  <dialog>, Space=49'; press 1.8 '  Tab=48' '  Escape=53'
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-di;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
kill $yes; osascript -e 'tell application "VoiceOver" to quit' > /dev/null 2>&1; sleep 2; pkill -x VoiceOver; rm -rf /tmp/m "$H"; true
