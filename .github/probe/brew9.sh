#!/bin/bash
. .github/mac-tools.sh; set +u; export HOMEBREW_NO_ENV_HINTS=1; A=/Applications/Hemoglobin.app
L=$(grep -o 'brew install [a-z0-9/ -]*hemoglobin' README.md | head -1); echo "the README's line: $L"; rm -rf "$HOME/Library/Application Support/hemo"; T=$(date +%s)
bash -c "$L" 2>&1 | grep -v "^#\|^$" | tail -n 14 | cut -c1-200; echo "after $(($(date +%s) - T)) s: $(hemo --version), hemo is $(readlink "$(which hemo)")"
xattr -lr $A | grep -c quarantine | sed 's/^/marks of a download: /'; codesign --verify --strict --deep $A && echo 'the signature is whole'; brew list --cask --versions hemoglobin
(open $A; echo "open: $?") & sleep 6; hands key 37 cmd wait 300 type 'https://en.wikipedia.org/wiki/Tea' key 36 wait 6000; title 'a website'; shot 'brew-website'
for p in CoreServicesUIAgent SecurityAgent; do q=$(events "tell process \"$p\" to get value of every static text of window 1"); case $q in *rror*) ;; *) echo "macOS asks ($p): $q" | cut -c1-300;; esac; done
T=$(date +%s); brew uninstall --cask hemoglobin 2>&1 | cut -c1-300 | sed 's/^/  /'; for i in $(seq 30); do n=$(pgrep -x hemo | wc -l | tr -d ' '); [ $n = 0 ] && break; sleep 0.5; done; echo "uninstalled while it was open, after $(($(date +%s) - T)) s: $n processes, $(ls -d $A 2>/dev/null || echo no app), $(which hemo || echo no hemo)"
[ $n = 0 ] || { ps -axo pid,ppid,etime,command | grep '[h]emo' | grep -v runner/work | cut -c1-160; shot 'brew-left'; for p in UserNotificationCenter CoreServicesUIAgent; do events "tell process \"$p\" to get {value of every static text of window 1, name of every button of window 1}" | cut -c1-300; done; }
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; true
