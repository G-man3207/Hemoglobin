#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
echo '<!doctype html><title>Auto</title><input id=a autofocus><script>const tell = () => document.title = `Auto [${a.value}] ${document.activeElement.id || document.activeElement.tagName} ${document.hasFocus() ? "keyboard" : "none"}`; setInterval(tell, 100)</script>' > site/auto.html
echo '<!doctype html><title>Script</title><input id=a><script>a.focus(); const tell = () => document.title = `Script [${a.value}] ${document.activeElement.id || document.activeElement.tagName} ${document.hasFocus() ? "keyboard" : "none"}`; setInterval(tell, 100)</script>' > site/script.html
name() { events "get name of window 1 of $W1" | sed 's/ — Hemoglobin//; s/ - Google Chrome.*//' | cut -c1-80; }
for k in 1 2; do for which in ${WHO:-old trial chrome}; do
  case $which in chrome) W1='process "Google Chrome"'; rm -rf "$HOME/Library/Application Support/Google/Chrome"; defaults write com.google.Chrome DefaultBrowserSettingEnabled -bool false; A=$C;; *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; A=/tmp/m/Hemoglobin.app;; esac
  echo "=== $which"; for page in auto script; do
    case $which in chrome) pkill -x 'Google Chrome'; sleep 2; open -a "$A" --args --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "$U/$page.html";; *) pkill -x hemo; sleep 1; rm -rf "$H"; open -a "$A" "$U/$page.html";; esac
    sleep 6; hands type 'abc' wait 700; echo "  $page, the browser was closed: $(name)"; [ $k = 1 ] && shot "$which-$page"
    open -a "$A" "$U/$page.html?again"; sleep 2.5; hands type 'def' wait 700; echo "  $page, it was open: $(name)"
    hands key 15 cmd wait 1500 type 'ghi' wait 700; echo "  $page, after Command+R: $(name)"; done
  case $which in chrome) pkill -x 'Google Chrome';; *) pkill -x hemo;; esac; sleep 2; done; done
rm -rf /tmp/m "$H"; true
