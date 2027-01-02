#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//'; }
echo '<!doctype html><title>Paper</title><style>body { margin: 0; font: 24px system-ui } .edge { border: 4px solid red; height: 940px; box-sizing: border-box }</style><div class=edge>The frame has 940 pixels, a sheet of Letter has 981 and one of A4 1048</div><p>Behind it</p><button onclick="print()">Print</button>' > site/paper.html
which ippeveprinter ipptool lp lpstat lpadmin; mkdir -p /tmp/spool; (ippeveprinter -d /tmp/spool -k -p 8501 -f application/pdf,image/urf,image/pwg-raster -M Pretended -m 'Letter Writer 100' 'Letter Writer' > /tmp/printer.txt 2>&1 &); sleep 3
sudo lpadmin -p Letter_Writer_100 -D 'Letter Writer 100' -E -v ipp://localhost:8501/ipp/print -m everywhere 2>&1 | head -3; lpoptions -d Letter_Writer_100 | head -c 300; echo; echo "  lpstat: $(LC_ALL=C lpstat -d), $(lpstat -e | tr '\n' ' ')"; lpoptions -p Letter_Writer_100 -l | grep -i 'pagesize\|media' | cut -c1-200; defaults read -g AppleLocale; defaults read -g AppleLanguages | tr '\n' ' '; echo
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 653}" > /dev/null; sleep 1; go http://127.0.0.1:8765/paper.html
came() { sleep ${2:-6}; for f in $(ls -t /tmp/spool | head -1); do echo "  $1: the printer got $f, $(stat -f %z /tmp/spool/$f) bytes, $(strings /tmp/spool/$f | grep -o 'MediaBox *\[[^]]*\]' | sort | uniq -c | tr '\n' ' ')"; cp /tmp/spool/$f out/came-$(ls /tmp/spool | wc -l | tr -d ' ').${f##*.}; done; lpstat -W completed 2>/dev/null | head -3; lpstat -o 2>/dev/null | head; }
hands key 35 cmd wait 3500; shot 'sheet'; now; /tmp/things tree 40 | grep -i 'AXButton\|AXPopUp\|AXCheck' | cut -c1-140 | tail -12; hands key 36 wait 1500; shot 'printed'; came 'Command+P and Enter'
go http://127.0.0.1:8765/paper.html; /tmp/things press AXButton Print | tail -1; sleep 3; shot 'by-the-page'; hands key 36 wait 1500; came 'print() of the page'
for f in out/came-*.pdf; do [ -f "$f" ] && sips -s format png "$f" --out "${f%.pdf}.png" > /dev/null 2>&1; done; tail -30 /tmp/printer.txt | cut -c1-200
hands key 12 cmd wait 2500; pkill ippeveprinter; sudo lpadmin -x Letter_Writer_100; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
