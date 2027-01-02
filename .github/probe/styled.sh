#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; swiftc -o /tmp/wins $P/wins.swift 2>&1 | grep error
echo '<!doctype html><title>rich</title><div contenteditable id=e style="min-height: 200px; border: 1px solid">x</div><script>e.focus(); getSelection().selectAllChildren(e); let heard = ""; const say = () => document.title = `${location.search.slice(1)} ${e.innerHTML} |${heard}`; e.oninput = say; e.onpaste = () => { heard += " paste"; say() }; onkeydown = k => { if (k.key.length === 1 || k.key === "Dead") { heard += ` ${k.key}`; say() } }; say()</script>' > site/rich2.html
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }; case " ${WHO:-old} " in *' old '*) curl -fsSL -o /tmp/old.zip https://github.com/G-man3207/Hemoglobin/releases/download/v${OLD:-0.6.6}/Hemoglobin-macos-arm64.zip;; esac
clip() { osascript -l JavaScript -e 'ObjC.import("AppKit"); const p = $.NSPasteboard.generalPasteboard; p.clearContents; p.setStringForType("<b>bold</b> words", "public.html"); p.setStringForType("bold words", "public.utf8-plain-text")' > /dev/null; }
[ "$(sw_vers -productVersion | cut -d. -f1)" -ge 27 ] && echo "  without the question here" || for id in io.hemoglobin.hemo com.google.Chrome; do defaults write $id EnablePasteboardPrivacyDeveloperPreview -bool yes; done
said() { echo "    $1: $(events "get name of window 1 of $W" | sed 's/ — Hemoglobin//g; s/ - Google Chrome//g')$(/tmp/wins | grep -o "UserNotificationCenter/[^;]*\|CoreServicesUIAgent/[^;]*" | sed 's/^/   A QUESTION: /')"; }
for which in ${WHO:-old trial chrome safari}; do
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; ("$C" --user-data-dir=/tmp/c-styled --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; app=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6;; esac
  echo "  $which"; events "set frontmost of $W to true" > /dev/null
  echo "    its menu shows: $(events "get {value of attribute \"AXMenuItemCmdChar\", value of attribute \"AXMenuItemCmdModifiers\"} of (every menu item of menu 1 of menu bar item \"Edit\" of menu bar 1 of $W whose name is \"Paste and Match Style\")")"
  for k in ABC Swedish-Pro French Russian DVORAK-QWERTYCMD Dvorak SwissGerman; do
    v=9; [ $k = Dvorak ] && v=47
    open -a "$app" "http://127.0.0.1:8765/rich2.html?$k"; sleep 2; hands writes com.apple.keylayout.$k wait 700 > /dev/null; clip; sleep 0.5
    hands key $v cmd alt shift wait 1100; said 'Option+Shift+Command+V'; hands key $v cmd shift wait 1100; said 'Shift+Command+V'; hands key $v cmd alt wait 900; said 'Option+Command+V'
    /tmp/wins | grep -q "UserNotificationCenter\|CoreServicesUIAgent" && { shot "$which-$k-question"; hands key 53 wait 500; }
  done
  hands writes com.apple.keylayout.ABC wait 500 > /dev/null; shot "$which-end"
  events "click menu bar item \"Edit\" of menu bar 1 of $W" > /dev/null; sleep 1; shot "$which-menu"; hands key 53 wait 300 key 53 wait 300
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-styled;; safari) pkill Safari;; *) pkill -x hemo;; esac; sleep 2
done
for id in io.hemoglobin.hemo com.google.Chrome; do defaults delete $id EnablePasteboardPrivacyDeveloperPreview 2> /dev/null; done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo; true
