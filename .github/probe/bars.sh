#!/bin/bash
. .github/mac-tools.sh; set +u
cat > site/bars.html <<'PAGE'
<!doctype html><meta charset=utf-8><title>bars</title><style>body { margin: 0; height: 12000px; background: repeating-linear-gradient(#fff 0 100px, #def 100px 200px) }</style><script>let heard = ''; const say = () => { document.title = `at ${Math.round(scrollY)}, ${innerWidth}x${innerHeight}${heard}` }; addEventListener('scroll', say); addEventListener('mousedown', () => { heard += ' press'; say() }); addEventListener('resize', say); say()</script>
PAGE
C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; make_app; swiftc -version 2>&1 | head -1 > /dev/null
W() { echo "window 1 of (first process whose name is \"$p\" and background only is false)"; }
now() { sleep 0.5; echo "  $1: $(events "get name of $(W)" | sed 's/ — Hemoglobin//; s/ - Google Chrome//')"; }
begin() { # WHO
  case $1 in
    ours) p=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5;;
    chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-$RANDOM --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;;
    safari) p=Safari; open -a Safari "http://127.0.0.1:8765/second.html"; sleep 8;;
  esac
  events "set frontmost of process \"$p\" to true" > /dev/null; events "set position of $(W) to {25, 40}" > /dev/null; events "set size of $(W) to {900, 640}" > /dev/null; sleep 1; load; read -r x y w h <<< "$(events "get {position, size} of $(W)" | tr -d ,)"; X=$((x + w - 5)); LOW=$((y + h - 120)); HIGH=$((y + 180))
}
load() { hands key 37 cmd wait 400 type "http://127.0.0.1:8765/bars.html?$RANDOM" key 36 wait 2000; }
end() { case $1 in ours) hands key 12 cmd;; chrome) pkill -f 'Google Chrome';; safari) pkill Safari;; esac; sleep 3; }
presses() {
  echo "  a program that asks the window for its document gets: $(events "get value of attribute \"AXDocument\" of $(W)" | cut -c1-160)"
  now 'to begin with'; hands click $X $LOW wait 900; now 'one click below the handle'; hands click $X $LOW wait 900; now 'another one'
  hands click $X $HIGH wait 900; now 'one above it'; load; hands down $X $LOW wait 2500; shot "bars-$1-held"; hands up $X $LOW wait 600; now 'held for 2.5 s'
  load; hands press $X $LOW alt wait 900; now 'with Option'; load; hands down $X $LOW wait 200 drag $X $((LOW + 10)) wait 100 drag $X $((LOW + 20)) wait 200 up $X $((LOW + 20)) wait 500; now 'pressed and moved down by 20'
}
defaults write -g AppleShowScrollBars -string Always; killall cfprefsd; sleep 1
for who in ours chrome safari; do echo "--- $who, bars always there"; begin $who; presses $who; end $who; done
defaults write -g AppleScrollerPagingBehavior -bool true; killall cfprefsd; sleep 1
for who in ours chrome safari; do echo "--- $who, jump to the spot that is clicked"; begin $who; hands click $X $LOW wait 900; now 'one click'; load; hands press $X $LOW alt wait 900; now 'with Option'; end $who; done
defaults delete -g AppleScrollerPagingBehavior; defaults write -g AppleShowScrollBars -string WhenScrolling; killall cfprefsd; sleep 1
for who in ours chrome safari; do echo "--- $who, bars while something scrolls"; begin $who
  hands move $((x + 400)) $((y + 300)) fingers 0 -60 4 off wait 100 move $X $((y + 200)) wait 3000; now 'after some fingers'; shot "bars-$who-stays"
  hands down $X $((y + 125)) wait 200 drag $X $((y + 175)) wait 100 drag $X $((y + 225)) wait 300 up $X $((y + 225)) wait 500; now 'held and moved down by 100'
  hands move $((x + 400)) $((y + 300)) wait 3000; shot "bars-$who-gone"; end $who; done
defaults delete -g AppleShowScrollBars; true
