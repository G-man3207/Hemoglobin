#!/bin/bash
. .github/mac-tools.sh
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
defaults write com.apple.lookup.shared LookupSuggestionsDisabled -bool true
make_app
echo '<!doctype html><title>Words</title><body style="margin: 20px; font: 20px/30px system-ui"><p id=p>Some wonderful text about tea</p><p>Another <a href="/second.html">elephant</a> here</p><button id=b>Update to 1</button><script>setTimeout(() => { b.textContent = "It is on its way"; b.disabled = true }, 9000); setTimeout(() => { b.textContent = "Restart with 1"; b.disabled = false }, 12000)</script>' > site/words.html
try() { # NAME RULES
  rm -f out/words-said.txt; open --env "HEMO_RULES=$2" --stderr $PWD/out/words-said.txt out/Hemoglobin.app; sleep ${3:-3.5}; go http://127.0.0.1:8765/words.html
  hands move $(at 110 116) wait 300 key 2 cmd ctrl wait 2500; grep -q 'macOS wants a word' out/words-said.txt && r=YES || r=no; echo "$1: $r"
}
try 'locked in, as always' '' 6; shot 'word'; hands key 53 wait 600 click $(at 110 116) wait 700 key 2 cmd ctrl wait 2500; shot 'word-clicked'; hands key 53 wait 500 click $(at 60 116) 2 wait 500
echo "Services: $(events "tell $US to get name of every menu item of menu 1 of menu item \"Services\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1" | head -c 120)"
for i in 1 2 3; do /tmp/things all AXButton 'Restart with' | grep -v ^process | head -1; /tmp/things all AXButton 'Update to' | grep -v ^process | head -1; sleep 1; done
hands key 12 cmd wait 1500; grep -v '^ *$' out/words-said.txt | head -70
sudo log show --last 1m --style compact --predicate 'eventMessage CONTAINS "deny"' 2>/dev/null | grep -i 'hemo' | sed 's/.*Sandbox: //; s/([0-9]*)//' | cut -c1-200 | sort | uniq -c | sort -rn | head -40
try 'all of it allowed' '(allow default)'; all=$r; shot 'word-allowed'; hands key 53 wait 300 key 12 cmd wait 1500; grep -v '^ *$' out/words-said.txt | head -40
[ $all = YES ] && for rule in 'process-info*' 'lsopen' 'appleevent-send' 'file-write*' 'file-read-data' 'mach-lookup' 'network*' 'process-exec* process-fork' 'user-preference-write' 'sysctl-read' 'signal' 'job-creation'; do try "allowed: $rule" "(allow $rule)" 2.5; hands key 53 wait 200 key 12 cmd wait 1200; done
rm -r out/Hemoglobin.app
