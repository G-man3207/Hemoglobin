#!/bin/bash
. .github/mac-tools.sh
defaults write com.apple.lookup.shared LookupSuggestionsDisabled -bool true
echo '<!doctype html><title>Words</title><body style="margin: 20px; font: 20px/30px system-ui"><p id=p>Some wonderful text about tea</p><p>Another <a href="/second.html">elephant</a> here</p>' > site/words.html
for where in '110 116 word' '130 166 link'; do
  read -r x y name <<< "$where"; make_app > /dev/null 2>&1; open -a $PWD/out/Hemoglobin.app http://127.0.0.1:8765/words.html; sleep 5
  hands move $(at $x $y) wait 500 key 2 cmd ctrl wait 2500; shot "looked-up-$name"; hands key 53 wait 300; pkill hemo; sleep 1.5
done
rm -r out/Hemoglobin.app
