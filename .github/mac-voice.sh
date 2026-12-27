#!/bin/bash
# The window for those who don't see it, tried with the hemo in this folder: first what the accessibility API says of it (mac-things.swift), then VoiceOver
# itself, whose words show on the screen as well. Pictures of that go to out/.
. .github/mac-tools.sh
cat > site/voice.html <<'PAGE'
<!doctype html><html lang=en><title>Voice</title><style>body { font: 16px system-ui; margin: 24px } p { width: 420px }</style>
<nav aria-label=Site><a href="/second.html">Home</a> <a href="#news">News below</a></nav>
<main><h1>Tea and more</h1><p id=p>We sell <b>fresh</b> tea, <a href="/second.html">green and black</a>, since 1999. It comes in bags 😀 or loose, as you like it.</p>
<h2 id=news>News</h2><ul><li>First thing<li>Second thing</ul>
<table><caption>Prices</caption><tr><th>Name<th>Price<tr><td>Assam<td>3<tr><td>Sencha<td>5</table>
<form onsubmit="event.preventDefault(); said.textContent = 'Thanks, ' + who.value"><label>Your name <input id=who></label> <label>Password <input type=password value=abc></label> <label><input type=checkbox id=box> Often</label>
<select id=size aria-label=Size><option>Small<option>Large</select> <input id=far type=range aria-label=Amount min=0 max=10 value=4> <button type=button aria-expanded=false onclick="this.setAttribute('aria-expanded', this.getAttribute('aria-expanded') !== 'true')">More</button> <button>Send</button></form>
<textarea id=t aria-label=Notes>One line
and another</textarea><div role=status id=said></div><img alt="A cup" width=40 height=40 src=x.png><details><summary>Where</summary>In town</details>
<iframe title=Map height=80 srcdoc="<h3>Inside</h3><p>of a frame</p>"></iframe></main><footer>The end</footer>
<script>
const tell = () => { document.title = `Voice [${who.value}] ${box.checked} ${size.value} ${far.value} [${t.value.replace(/\n/g, '↩')}] “${getSelection()}” ${document.activeElement.id}` }
for (const type of ['input', 'change', 'submit', 'focusin', 'selectionchange']) document.addEventListener(type, () => setTimeout(tell, 30))
</script>
PAGE
costs() { top -l 2 -s 4 -stats pid,ppid,cpu,mem,command | grep hemo | tail -n $(($(pgrep hemo | wc -l))); }
go() { hands key 37 cmd wait 300 type "$1" key 36 wait 1500; }
things() { /tmp/things "$@" 2>&1 | cut -c1-400; }
limit() { perl -e 'alarm shift; exec @ARGV' "$@"; }
swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error
make_app; open out/Hemoglobin.app; sleep 5; go http://127.0.0.1:8765/voice.html
for i in $(seq 20); do [ "$(events "get name of window 1 of $US")" = 'Voice — Hemoglobin' ] && break; sleep 1; done
events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; shot page

echo '--- Before anybody asks, and after'; costs
things tree; things tree 3 | tail -1; costs
echo '--- Each kind of thing'
for x in 'AXWebArea ' 'AXHeading ' 'AXLink ' 'AXStaticText We sell' 'AXTextField Your' 'AXTextArea Notes' 'AXCheckBox ' 'AXPopUpButton Size' 'AXSlider ' 'AXButton More' 'AXTable ' 'AXCell ' 'AXRow ' 'AXImage ' 'AXDisclosureTriangle '; do things all "${x%% *}" "${x#* }"; done
echo '--- Looking for things'
for key in AXHeadingSearchKey AXLinkSearchKey AXLandmarkSearchKey AXTableSearchKey AXListSearchKey AXControlSearchKey AXGraphicSearchKey AXFrameSearchKey AXStaticTextSearchKey; do things find $key; done | grep -v '^process'
things read AXStaticText 'We sell'; things read AXHeading ''; things at $(at 100 200); things at $(at 40 60); things focus
echo '--- Using them'
things set AXTextField Your AXValue Ada press AXCheckBox '' does AXSlider '' AXIncrement; title 'filled in'
things watch 2 "osascript -l JavaScript .github/mac-hands.js key 48 key 48"; title 'after Tab'
things watch 2 "osascript -e 'delay 0.2'; /tmp/things press AXButton Send press AXButton More"; title 'sent'
things select AXTextArea Notes 4 8; title 'selected'; things set AXTextArea Notes AXSelectedText word focus; title 'written'
things press AXPopUpButton Size tree 5 | grep -i 'menu\|small\|large'; shot list; hands key 53
go http://127.0.0.1:8765/second.html; things tree | tail -4
echo '--- When nobody asked for a while'; go http://127.0.0.1:8765/voice.html; sleep 32; costs

echo '--- VoiceOver itself'
defaults write com.apple.VoiceOver4/default SCREnableAppleScript -bool YES
for d in com.apple.VoiceOverTraining com.apple.VoiceOver4/default; do defaults write $d doNotShowSplashScreen -bool true; done
sudo -n bash -c 'mkdir -p /private/var/db/Accessibility; printf a > /private/var/db/Accessibility/.VoiceOverAppleScriptEnabled'
vo() { limit 10 osascript -e "tell application \"VoiceOver\" to $1" 2>&1; }
/System/Library/CoreServices/VoiceOver.app/Contents/MacOS/VoiceOverStarter > /dev/null 2>&1 || osascript -e 'tell application "VoiceOver" to activate' &
# macOS asks whether this script may do that, and macOS 27 also whether the website above may be on the network.
sleep 8; vo 'get content of last phrase' & sleep 4; shot 'may-it'; hands click 600 373 wait 1000 click 571 340 wait 1500; wait $!; vo 'get content of last phrase'
events "set frontmost of $US to true"; sleep 1; hands click $(at 300 20) wait 1500; shot voice
# VoiceOver takes keys of its own only from System Events.
said() {
  local code=${1%% *} held=
  for m in ${1#"$code"}; do case $m in ctrl) held+=', control down';; alt) held+=', option down';; cmd) held+=', command down';; shift) held+=', shift down';; esac; done
  for ((i = 0; i < ${2:-1}; i++)); do
    if [[ $1 == *'ctrl alt'* ]]; then events "key code $code using {${held:2}}"; sleep 1.2; else hands key $1 wait 900; fi
    echo "  $(vo 'get content of last phrase') | $(vo 'tell vo cursor to get text under cursor')"
  done
}
echo 'into the page and on from thing to thing'; hands click $(at 700 300) wait 800; echo "  $(vo 'get content of last phrase')"
said '125 ctrl alt shift'; said '124 ctrl alt' 14; shot 'voice-text'
echo 'the same by its own script'; for step in 'move into item' 'move right' 'move right' 'move right' 'move right'; do echo "  $step: $(vo "tell vo cursor to $step") $(vo 'get content of last phrase') | $(vo 'tell vo cursor to get text under cursor')"; done
echo 'from heading to heading, link to link, to the table and on in there'; said '4 ctrl alt cmd' 2; said '37 ctrl alt cmd' 2; said '17 ctrl alt cmd'; said '125 ctrl alt shift'; said '124 ctrl alt' 3; said '125 ctrl alt'; shot 'voice-table'; said '126 ctrl alt shift'
echo 'a paragraph, a line, a sentence and a word of it'; said '4 ctrl alt cmd shift' 2; said '124 ctrl alt' 2; for code in 35 37 1 13; do said "$code ctrl alt"; done
echo 'Tab through the fields, and what is typed'; hands click $(at 145 460) wait 700; echo "  $(vo 'get content of last phrase')"; for word in t e 'a '; do hands type "$word" wait 600; echo "  $(vo 'get content of last phrase')"; done
said 123 2; said '123 alt'; said 48 5; shot 'voice-field'; said 49; said 125; said 53
hands click $(at 200 484) wait 700; said 126; said 124 2; said '125 cmd'
echo 'a page that says something'; things press AXButton Send | tail -1; sleep 1.5; echo "  $(vo 'get content of last phrase')"; shot 'voice-live'
echo 'our own bar'; said '37 cmd'; hands type 'exam' wait 900; echo "  $(vo 'get content of last phrase')"; said 125; hands key 53 key 53 wait 500; said '17 cmd'; said '31 cmd shift'; shot 'voice-bar'; hands key 53 wait 300 key 13 cmd wait 500; echo "  $(vo 'get content of last phrase')"
costs; vo quit; sleep 2; pgrep -fl VoiceOver || echo 'it is off again'
hands key 12 cmd wait 2500; echo "so many are left: $(pgrep hemo | wc -l)"
rm -r out/Hemoglobin.app
