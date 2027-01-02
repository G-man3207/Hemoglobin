#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; D=~/Downloads; mkdir -p $D ~/Desktop ~/Documents
echo 'tea and cake' > site/tea.txt; (cd site && zip -q cake.zip tea.txt)
echo '<!doctype html><meta charset=utf-8><title>The bill</title><style>a { position: absolute; left: 40px; width: 200px; height: 40px; background: #cde }</style><h1>Three cups of tea</h1><a href=tea.txt download style="top: 100px">a text</a><a href=cake.zip style="top: 160px">a zip</a>' > site/bill.html
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }
hit() { local b; for i in 1 2 3 4 5 6; do b=$(limit 15 /tmp/things all $1 "$2" | sed -n 's/.* at \(-*[0-9]*\),\(-*[0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | tail -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'); [ -n "$b" ] && break; sleep 0.4; done; [ -n "$b" ] || { echo "  (NO '$2')"; return 1; }; hands click $b wait 600; }
notice() { limit 20 /tmp/things tree 40 | sed -E 's/^ *//; s/ at -?[0-9]+,.*$//' | grep -E "Saved|saved|kept|AXButton.*(Open|Show in)|\.png|\.pdf|tea|cake" | grep -vE "AXLink|AXHeading|AXWebArea|AXTab|AXRadio|AXWindow" | awk '!s[$0]++' | paste -sd'~' - | sed 's/~/ ~ /g' | cut -c1-420; }
finder() { sleep 1.5; echo "    in front: $(events 'get name of first process whose frontmost is true'), its window: $(events 'get name of window 1 of process "Finder"' | cut -c1-60), selected: $(osascript -e 'tell application "Finder" to get name of (item 1 of (get selection))' 2>&1 | cut -c1-90)"; events "set frontmost of $US to true" > /dev/null; sleep 0.8; }
begin() { open -a /tmp/m/Hemoglobin.app $U/bill.html; sleep 7; events "set position of window 1 of $US to {5, 30}" > /dev/null; events "set size of window 1 of $US to {1000, 700}" > /dev/null; sleep 0.8; }
end() { hands key 12 cmd wait 1500; pkill -x hemo; sleep 1; }
O=$((30 + 81)); text() { hands click 140 $((O + 120)) wait ${1:-900}; }; zipped() { hands click 140 $((O + 180)) wait ${1:-900}; }
bill() { hands key 37 cmd wait 300 type "$U/bill.html" key 36 wait 1500; }
folder() { sleep ${2:-1.4}; echo "  $1: panels $(events "count sheets of window 1 of $US"), for \"$(events "get value of text field 1 of sheet 1 of window 1 of $US" | sed 's/.*error.*/none/' | cut -c1-40)\", in \"$(events "get value of every pop up button of sheet 1 of window 1 of $US" | sed 's/.*error.*/none/' | cut -c1-80)\""; }
have() { sleep 1; echo "    $1: Downloads: $(ls ~/Downloads | tr '\n' ' ')| Desktop: $(ls ~/Desktop | tr '\n' ' ')| Documents: $(ls -R ~/Documents | tr '\n' ' ')"; }
for which in ${WHO:-trial}; do [ -f /tmp/$which.zip ] || continue; rm -rf "$H" /tmp/m $D/* ~/Desktop/* ~/Documents/*; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; begin; echo "=== $which: $(/tmp/m/Hemoglobin.app/Contents/MacOS/hemo --version)"
  echo '--- the notice'; hands key 1 cmd alt wait 1500; shot "$which-picture"; echo "  a picture of the page: $(notice)"; hit AXButton 'Open'; sleep 1; title '    Open leads to'; hands key 13 cmd wait 900; bill
  hands key 1 cmd alt wait 1500; hit AXButton 'Show in Finder'; finder
  hands key 35 cmd wait 3500; hit AXButton 'Save as PDF'; sleep 1.5; shot "$which-pdf"; echo "  Save as PDF: $(notice)"; hands key 53 wait 600; bill
  text 1500; shot "$which-text"; echo "  a small text: $(notice)"; hit AXButton 'Show in Finder'; finder; bill; zipped 1500; shot "$which-zip"; echo "  a zip, which we don't show: $(notice)"; have 'on the disk'; end
  echo '--- the folder of the panel'; rm -rf $D/* ~/Desktop/*; echo on > "$H/default/ask-save"; begin
  text; folder 'the first'; shot "$which-panel"; hands key 2 cmd wait 700 key 36 wait 900; have 'Command+D and Return'; zipped; folder 'the second'; shot "$which-panel-2"; hands key 36 wait 900; have 'Return'
  end; begin; text; folder 'after a new start'; shot "$which-panel-new-start"; hands key 0 cmd type 'again.txt' wait 200 key 36 wait 900; have 'after a new start, a name and Return'; bill; text; mkdir -p ~/Documents/bills; hands key 5 cmd shift wait 900 type "$HOME/Documents/bills" wait 500 key 36 wait 900 key 36 wait 1200; have 'by its path, a folder of its own'; bill; zipped; folder 'the next'; hands key 53 wait 700
  rm -rf ~/Documents/bills; text; folder 'that folder is gone'; shot "$which-panel-gone"; hands key 36 wait 900; have 'Return'; end; done
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf /tmp/m "$H"; true
