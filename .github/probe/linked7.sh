#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765
swiftc -o /tmp/linked $P/linked.swift 2>&1 | grep error; swiftc -o /tmp/heard $P/heard.swift 2>&1 | grep error
printf '%s\n' AXFocusedUIElementChanged AXSelectedTextChanged AXLoadComplete AXLayoutComplete AXLayoutChanged AXElementBusyChanged AXUIElementDestroyed AXCreated AXValueChanged AXTitleChanged AXSafariOpenedLink AXFocusedWindowChanged AXMainWindowChanged AXAnnouncementRequested AXLiveRegionChanged AXWindowCreated AXWindowMoved AXWindowResized AXScrolledByPage AXElementScrolledByPage AXActiveElementChanged AXRowCountChanged AXSelectedChildrenChanged > /tmp/names
python3 - <<'PY'
names = dict(h2='a heading', p='a paragraph', span='words in a paragraph', a='an empty anchor', div='a box with text and more', section='a section', li='an item of a list', td='a cell', img='a picture', hidden='something hidden', empty='an empty box', input='a field', button='a button', dl='a term', wide='a box with only boxes', named='an anchor by its name', label='a landmark', none='nothing that is there')
links = ''.join(f'<p><a href="#{k}">To {v}</a></p>' for k, v in names.items()) + '<p><a href="#top">To the top</a></p><p><a href="#">To nothing</a></p><p><a href="linked.html#h2">To a heading, by the whole address</a></p><p><a href="other.html#h2">To another page</a></p><p><a href="#h2" role=button>A button to a heading</a></p>'
rest = '''<h2 id=h2>The heading</h2><p id=p>The paragraph has <b>two</b> parts.</p><p>In here are <span id=span>some words</span> that count.</p><a id=a></a><p>Behind the empty anchor.</p>
<div id=div>Text of the box <p>and a paragraph in it</p></div><section id=section><h3>Heading of the section</h3><p>Its text.</p></section><ul><li>One<li id=li>Two <a href="x.html">with a link</a></ul>
<table><tr><th>Name<th>Price<tr><td>Assam<td id=td>three</table><img id=img alt="A cup" width=40 height=40 src=x.png><div id=hidden style="display: none">Not to be seen</div><div id=empty></div><p>Behind the empty box.</p>
<label>Name <input id=input></label> <button id=button>Press</button><dl><dt id=dl>Term<dd>Meaning</dl><div id=wide><div><div>Deep text</div></div><div>More of it</div></div><a name=named></a>Loose words behind a name<nav id=label aria-label=Site><a href="y.html">Home</a></nav>'''
open('site/linked.html', 'w').write('<!doctype html><html lang=en><title>Links</title><style>body { font: 16px system-ui }</style>' + links + rest + '<div style="height: 2000px"></div>')
fill = lambda what, n: ''.join(f'<p>{what} number {i}, of which there are many.</p>' for i in range(n))
open('site/arrive.html', 'w').write('<!doctype html><html lang=en><title>Tea shop</title><h1>Tea shop</h1><p><a href="#prices">To the prices</a></p>' + fill('First thing', 40) + '<h2 id=prices>Prices of tea</h2><p>Assam costs three.</p>' + fill('Second thing', 40))
PY
echo '<!doctype html><title>Before</title><p><a href="arrive.html">The shop</a>' > site/before.html
for which in ${WHO:-chrome safari trial}; do
  case $which in chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-ar --no-first-run --no-default-browser-check --disable-search-engine-choice-screen --force-renderer-accessibility "$U/linked.html" > /dev/null 2>&1 < /dev/null) & sleep 9;;
    safari) W1='process "Safari"'; open -a Safari "$U/linked.html"; sleep 8;;
    *) [ -f /tmp/$which.zip ] || continue; W1=$US; rm -rf "$H" /tmp/m; mkdir /tmp/m; ditto -xk /tmp/$which.zip /tmp/m; open -a /tmp/m/Hemoglobin.app $U/linked.html; sleep 7;; esac
  echo "=== $which"; events "set frontmost of $W1 to true" > /dev/null; pid=$(events "get unix id of $W1"); /tmp/linked $pid > /dev/null; sleep 2; /tmp/linked $pid
  hands key 37 cmd wait 300 type "$U/arrive.html" key 36 wait 3000 key 48 wait 500 key 48 alt wait 300; echo '    a link into the page, by Enter:'; hands click 700 150 wait 500 key 48 wait 300; /tmp/heard $pid 4 'osascript -l JavaScript .github/mac-hands.js key 36'
  hands key 37 cmd wait 300 type "$U/before.html" key 36 wait 3000 click 700 150 wait 500 key 48 wait 300; echo '    a link to another page, by Enter:'; /tmp/heard $pid 5 'osascript -l JavaScript .github/mac-hands.js key 36'; shot "$which"
  case $which in chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-ar;; safari) pkill -x Safari;; *) hands key 12 cmd wait 2000; pkill -x hemo;; esac; sleep 2; done
rm -rf /tmp/m "$H"; true
