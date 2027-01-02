#!/bin/bash
. .github/mac-tools.sh
cp .github/probe/film.html site/film.html
make_app; open --stderr $PWD/out/film-said.txt out/Hemoglobin.app; sleep 5; hands key 37 cmd wait 300 type http://127.0.0.1:8765/film.html key 36 wait 5000
for i in $(seq 24); do screencapture -C -x -t jpg out/film-$(printf %02d $i).jpg; sleep 0.1; done
hands wheel 0 -300 wait 700; shot 'film-scrolled'; hands wheel 0 300 wait 500
hands key 3 cmd ctrl wait 3000; for i in $(seq 25 32); do screencapture -C -x -t jpg out/film-$(printf %02d $i).jpg; sleep 0.1; done; hands key 3 cmd ctrl wait 2000
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"; ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; head -5 out/film-said.txt
rm -r out/Hemoglobin.app
