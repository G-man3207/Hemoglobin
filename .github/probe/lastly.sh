#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; cp $P/in.html site/; make_app; A=$PWD/out/Hemoglobin.app; rm -rf "$HOME/Library/Application Support/hemo"
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1500}; }
now() { sleep 0.5; events "get name of window 1 of $US" | sed 's/ — Hemoglobin//' | cut -c1-90; }
says() { local s; s=$(now); if grep -qE -- "$2" <<< "$s"; then echo "  ok    $1"; else echo "  WRONG $1: “${s}”, without $2"; fi; }
focus() { echo "  $1: $(/tmp/things focus | cut -c1-120)"; }
python3 - <<'W'
long = 'お知らせ：年末年始の営業時間と配送についての大切なご案内をお読みください。' * 4
open('site/long.html', 'w').write(f'<!doctype html><meta charset=utf-8><title>{long}</title><p style="font: 30px system-ui">A page with a long title</p>')
open('site/link.html', 'w').write(f'<!doctype html><meta charset=utf-8><title>Link</title><a style="font: 60px system-ui; display: block; padding: 40px" href="data.bin" download="{long}.csv">A large link</a>')
open('site/data.bin', 'w').write('a,b\n1,2\n')
W
(ippeveprinter -d /tmp/spool -k -p 8501 -f application/pdf,image/urf,image/pwg-raster -M Pretended -m 'Letter Writer 100' 'Letter Writer' > /tmp/printer.txt 2>&1 &); mkdir -p /tmp/spool; sleep 3; sudo lpadmin -p Letter_Writer_100 -D 'Letter Writer 100' -E -v ipp://localhost:8501/ipp/print -m everywhere 2>&1 | head -3; lpoptions -d Letter_Writer_100 > /dev/null
open $A; sleep 5; events "set position of window 1 of $US to {25, 40}" > /dev/null; events "set size of window 1 of $US to {973, 653}" > /dev/null; sleep 1; go http://127.0.0.1:8765/in.html; says 'the page' '^In: y0'
echo '--- Command+L, once, twice, three times'
hands key 37 cmd wait 400 key 37 cmd wait 400 type '127.0.0.1:8765/second.html' key 36 wait 1500; says 'twice' '^Second'
hands key 37 cmd wait 400 key 37 cmd wait 400 key 37 cmd wait 400 type '127.0.0.1:8765/in.html' key 36 wait 1500; says 'three times' '^In'
hands key 37 cmd wait 400 key 53 wait 300 key 53 wait 300 key 37 cmd wait 400 type '127.0.0.1:8765/second.html' key 36 wait 1500; says 'after Escape' '^Second'
echo '--- F6'
hands click $(at 500 400) wait 300; for i in 1 2 3 4; do hands key 97 wait 500; focus "F6, $i times"; done; shot 'f6'; hands click $(at 500 400) wait 300 key 97 wait 400 type '127.0.0.1:8765/in.html' key 36 wait 1500; says 'and an address after F6' '^In'
echo '--- Long names'
go http://127.0.0.1:8765/long.html; hands key 35 cmd wait 4000; shot 'sheet-long'; now; hands key 36 wait 2000; shot 'printed-long'; sleep 6; ls -l /tmp/spool | tail -2 | cut -c1-150; hands key 53 wait 500
hands key 35 cmd wait 3500; /tmp/things press AXButton 'Save as PDF' | tail -1; sleep 3; shot 'saved-long'; hands key 53 wait 500 key 53 wait 300; ls ~/Downloads | sed 's/^\(.\{12\}\).*\(.\{8\}\)$/  \1 … \2/'
go http://127.0.0.1:8765/link.html; hands click $(at 200 170) wait 2500; ls ~/Downloads | sed 's/^\(.\{12\}\).*\(.\{8\}\)$/  \1 … \2/'; shot 'downloaded-long'
hands key 12 cmd wait 2500; pkill ippeveprinter; sudo lpadmin -x Letter_Writer_100; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf out/Hemoglobin.app; true
