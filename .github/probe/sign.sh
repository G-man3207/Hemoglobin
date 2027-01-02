#!/bin/bash
. .github/mac-tools.sh; set +u; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || { make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app; }
E='process "TextEdit"'; defaults write com.apple.finder CreateDesktop -bool true; echo '<!doctype html><meta charset=utf-8><title>A page to keep</title><h1>A page to keep</h1>' > site/kept.html
has() { events "get value of text area 1 of scroll area 1 of window 1 of $E" | tr '\n' '|'; }
drag() { hands move $(($1 - 3)) $2 wait 200 down $1 $2 wait 150 drag $(($1 + 8)) $(($2 + 5)) wait 60 drag $(($1 + 30)) $(($2 + 20)) wait 200 drag $3 $4 wait 700 drag $(($3 + 4)) $4 wait 400 up $(($3 + 4)) $4 wait 1500; }
for which in ${WHO:-safari chrome old}; do
  case $which in chrome) W='process "Google Chrome"'; app='Google Chrome'; X=158; Y=123; ("$C" --user-data-dir=/tmp/c-sign --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) W='process "Safari"'; app=Safari; X=396; Y=86; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
    textedit) continue;;
    *) [ -f /tmp/$which.zip ] || continue; W=$US; X=153; Y=118; rm -rf "$HOME/Library/Application Support/hemo" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; app=/tmp/m/Hemoglobin.app; open $app; sleep 6;; esac
  echo "  $which"; open -a "$app" "http://127.0.0.1:8765/kept.html"; sleep 2.5; events "set position of window 1 of $W to {20, 60}" > /dev/null; events "set size of window 1 of $W to {560, 480}" > /dev/null; sleep 1
  printf '{\\rtf1\\ansi }' > /tmp/taken.rtf; open -a TextEdit /tmp/taken.rtf; sleep 3; for x in 'position of window 1 to {620, 100}' 'size of window 1 to {380, 300}'; do events "tell $E to set $x" > /dev/null; done
  hands key 0 cmd key 51 wait 200; events "set frontmost of $W to true" > /dev/null; sleep 0.8; ls ~/Desktop > /tmp/desk-before
  drag $X $Y 800 200; echo "    into TextEdit: [$(has)]"; shot "$which-text"; hands key 53 wait 400
  events "set frontmost of $W to true" > /dev/null; sleep 0.6; drag $X $Y 300 640; f=$(ls ~/Desktop | grep -v -x -F -f /tmp/desk-before | head -1); echo "    onto the desktop: “$f” $(plutil -p "$HOME/Desktop/$f" 2>/dev/null | tr -d '\n' | cut -c1-200)"; shot "$which-desk"; [ -n "$f" ] && rm -f "$HOME/Desktop/$f"
  hands key 53 wait 300 click $X $Y wait 900; shot "$which-click"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-sign;; safari) pkill Safari;; *) pkill -x hemo;; esac; pkill TextEdit; sleep 2
done; rm -rf /tmp/m "$HOME/Library/Application Support/hemo"; true
