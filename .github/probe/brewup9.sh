#!/bin/bash
. .github/mac-tools.sh; set +u; export HOMEBREW_NO_ENV_HINTS=1 HOMEBREW_NO_AUTO_UPDATE=1; A=/Applications/Hemoglobin.app; H="$HOME/Library/Application Support/hemo"; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
cat > site/keep.html <<'PAGE'
<!doctype html><title>keep</title><body style="margin: 0; font: 40px/100px system-ui"><script>
const n = location.search.slice(1), had = `${document.cookie || 'no cookie'}, ${localStorage.kept ?? 'nothing'}`
document.cookie = `seen${n}=yes; max-age=999999`; localStorage.kept = (localStorage.kept ?? '') + n
for (let i = 0; i < 60; i++) document.write(`<div style="background: hsl(${i * 37 + n * 90} 60% 85%)">Page ${n}, part ${i}</div>`)
setInterval(() => document.title = `Page ${n}: ${had} at ${Math.round(scrollY)}`, 200)
</script>
PAGE
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1200; }
middle() { /tmp/things all AXButton "$1" | sed -n 's/.* at \([0-9]*\),\([0-9]*\) \([0-9]*\)x\([0-9]*\)$/\1 \2 \3 \4/p' | head -1 | awk '{ print int($1 + $3 / 2), int($2 + $4 / 2) }'; }
tabs() { echo "$1:"; for i in 18 19 20 21 23; do hands key $i cmd wait 900; echo "  $(title "tab $i")"; done; }
state() { echo "$1: $(hemo --version), Homebrew says $(brew list --cask --versions hemoglobin | tr -d '\n'), $(codesign --verify --strict --deep $A 2> /dev/null && echo 'the signature is whole' || echo 'THE SIGNATURE IS BROKEN'), marks of a download: $(xattr -lr $A | grep -c quarantine), processes: $(pgrep -x hemo | wc -l | tr -d ' ')"
  echo "  outdated: [$(brew outdated --cask 2> /dev/null | grep hemo | tr '\n' ' ')], with --greedy: [$(brew outdated --cask --greedy 2> /dev/null | grep hemo | tr '\n' ' ')]"; }
up() { local t; t=$(date +%s); brew upgrade --cask hemoglobin 2>&1 | grep -v '^#\|^$' | tail -n 14 | cut -c1-220 | sed 's/^/  | /'; echo "  brew upgrade took $(($(date +%s) - t)) s"; }
brew tap g-man3207/tap 2>&1 | tail -1; T=$(brew --repo g-man3207/tap); git -C "$T" log --oneline -3 | cat; main=$(git -C "$T" rev-parse HEAD)
for way in ${WAYS:-brew own}; do echo "=== by $way"; rm -rf "$H" ~/Library/Caches/hemo; mkdir -p "$H/default"
  printf '%s\n' '[Favourites]' 'http://127.0.0.1:8765/keep.html?8 Favourite' '[Pinned]' 'http://127.0.0.1:8765/keep.html?9 Pinned one' '[Bookmarks]' 'http://127.0.0.1:8765/keep.html?7 A bookmark' > "$H/default/bookmarks"
  git -C "$T" checkout -q "$main~${BACK:-1}"; brew install --cask g-man3207/tap/hemoglobin 2>&1 | grep -i 'error\|installed'; state 'the version before'
  open $A; sleep 6; go 'http://127.0.0.1:8765/keep.html?1'; for i in 2 3 4; do hands key 17 cmd wait 500; go "http://127.0.0.1:8765/keep.html?$i"; done; hands key 1 cmd shift wait 1500; tabs 'open there'; shot "$way-old"
  git -C "$T" checkout -q "$main"; state 'the tap has a new one, and the browser is open'
  if [ $way = own ]; then events "click menu item \"About Hemoglobin\" of menu 1 of menu bar item \"Hemoglobin\" of menu bar 1 of $US" > /dev/null; sleep 2; for i in $(seq 15); do m=$(middle 'Update to'); [ -n "$m" ] && break; sleep 2; done; echo "  Update is at $m"; hands click $m wait 7000; shot 'own-restart'; hands click $m wait 7000; state 'after our own Update'; tabs 'with that one'; shot 'own-new'; fi
  up; state 'after brew upgrade'; shot "$way-upgraded"
  [ "$(pgrep -x hemo | wc -l)" -gt 0 ] || { open $A; sleep 6; title '  opened again'; shot "$way-again"; }
  tabs 'its tabs now'; shot "$way-tabs"; echo "  bookmarks: $(grep -c http "$H/default/bookmarks")"; for p in CoreServicesUIAgent SecurityAgent; do q=$(events "tell process \"$p\" to get value of every static text of window 1"); case $q in *rror*) ;; *) echo "  macOS asks ($p): $q" | cut -c1-300;; esac; done
  brew uninstall --cask hemoglobin 2>&1 | tail -n 3 | cut -c1-200 | sed 's/^/  | /'; sleep 2; echo "uninstalled: $(pgrep -x hemo | wc -l | tr -d ' ') processes, $(ls -d $A 2> /dev/null || echo no app), $(which hemo || echo no hemo), Homebrew: [$(brew list --cask --versions hemoglobin 2> /dev/null)], kept: $(ls "$H/default" | wc -l | tr -d ' ') files of the profile"; pkill -x hemo; done
ls ~/Library/Logs/DiagnosticReports 2>/dev/null | grep -i hemo; rm -rf "$H" ~/Library/Caches/hemo; true
