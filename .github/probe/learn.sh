#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; make_app
cat > /tmp/knows.swift <<'S'
import Cocoa
let c = NSSpellChecker.shared
for w in CommandLine.arguments.dropFirst() { print("  macOS has learned \(w): \(c.hasLearnedWord(w)), finds it wrong: \(c.checkSpelling(of: w, startingAt: 0).length > 0)") }
S
swiftc -o /tmp/knows /tmp/knows.swift 2>&1 | grep error; echo '<!doctype html><html lang=en><title>learn</title><body style="margin: 0"><textarea id=t style="position: absolute; left: 0; top: 0; width: 400px; height: 200px; font: 20px/30px monospace; border: 0; padding: 0; outline: 0"></textarea><script>t.focus(); t.oninput = () => document.title = t.value</script>' > site/learn.html
word=hemoglobinish; /tmp/knows $word; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {900, 600}" > /dev/null
hands key 37 cmd wait 400 type "http://127.0.0.1:8765/learn.html" key 36 wait 2500; hands click 300 180 wait 300 type "a $word word " wait 2500; title 'typed'; shot 'learn-before'
hands right 140 133 wait 1000; shot 'learn-menu'; /tmp/things all AXMenuItem '' 2>/dev/null | cut -c1-120 | head -14; /tmp/things press AXMenuItem 'Add to dictionary' | tail -1; sleep 2; shot 'learn-after'; /tmp/knows $word
echo "  the file of our own: $(tr '\n' ' ' < "$HOME/Library/Application Support/hemo/default/words")"; hands key 12 cmd wait 2000
swift - "$word" <<'S' 2>/dev/null
import Cocoa
NSSpellChecker.shared.unlearnWord(CommandLine.arguments.last!)
S
true
