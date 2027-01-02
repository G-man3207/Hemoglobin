#!/bin/bash
. .github/mac-tools.sh; set +u; P=.github/probe; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; M=com.apple.inputmethod; L=com.apple.keylayout; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; K=${KEYS:-$M.Kotoeri.RomajiTyping.Japanese $M.Korean.2SetKorean $M.SCIM.ITABC}
sed -n "/^cat > site\/early.html/,/^PAGE$/p; /^cat > \/tmp\/tongue.js/,/^JS$/p" $P/early10.sh > /tmp/parts.sh; . /tmp/parts.sh
writes() { osascript -l JavaScript /tmp/tongue.js 2>&1 | tail -1; }
pick() { local r; for i in 1 2 3; do r=$(osascript -l JavaScript /tmp/tongue.js "$1" 2>&1 | tail -1); [ "$r" = 0 ] && break; sleep 0.6; done; [ "$r" = 0 ] || echo "  $1 can't be chosen: $r"; sleep 0.5
  events 'set frontmost of process "Finder" to true' > /dev/null; sleep 1; events "set frontmost of $W1 to true" > /dev/null; sleep 1; }
page() { events "get name of every window of $W1" | grep -oE 'Early [-0-9]+ \[[^]]*\]' | head -1; }
field() { osascript -e "tell application \"System Events\" to tell $W1 to get value of attribute \"AXValue\" of (get value of attribute \"AXFocusedUIElement\")" 2>&1 | tr '\n' ' ' | sed 's/ *$//' | cut -c1-40; }
WHAT=([37]=address [17]='new tab' [3]=find [2]=bookmark [43]=settings)
try() { local how=$1 pause=$2 where=$3
  if [ $where = in ]; then hands click $((X + 200)) $((Y + HIGH + 40)) wait 300 key 0 cmd key 51 wait 150; else hands click $((X + 600)) $((Y + HIGH + 300)) wait 350; fi
  hands key $how cmd wait $pause key 40 wait 25 key 0 wait 25 key 40 wait 25 key 34; sleep ${REST:-1.1}; got=$(field); in=$(page | sed 's/^Early [-0-9]* //'); [ "$in" = '[]' ] || [ -z "$in" ] || got+=" P$in"
  [ -n "$4" ] && shot "$4"; hands key 53 wait 150 key 53 wait 150 key 53 wait 150; [ $how = 17 -o $how = 43 ] && hands key 13 cmd wait 500; true; }
for w in ${WHO:-trial old safari chrome}; do case $w in safari) W1='process "Safari"'; open -a Safari $U/early.html; sleep 8;; chrome) W1='process "Google Chrome"'; ("$C" --user-data-dir=/tmp/c-me --no-first-run --no-default-browser-check --disable-search-engine-choice-screen $U/early.html > /dev/null 2>&1 < /dev/null) & sleep 9;;
    *) [ -f /tmp/$w.zip ] || continue; W1=$US; rm -rf /tmp/m "$H"; mkdir /tmp/m; ditto -xk /tmp/$w.zip /tmp/m; open -a $A $U/early.html; sleep 6;; esac
  events "set position of window 1 of $W1 to {20, 40}" > /dev/null; events "set size of window 1 of $W1 to {960, 640}" > /dev/null; events "set frontmost of $W1 to true" > /dev/null; sleep 1.2
  read -r X Y <<< "$(events "get position of window 1 of $W1" | tr -d ,)"; read -r _ HIGH _ <<< "$(page)"; echo "=== $w: $(page), at $X $Y"; sum=
  for busy in ${BUSY:-0 400}; do pick $L.ABC; hands key 37 cmd wait 500 type "127.0.0.1:8765/early.html?$busy" key 36 wait 2500
    for k in $K; do pick "$k"; name=$(writes); for how in ${HOWS:-37 17 3 2}; do for where in out in; do
      try $how 1200 $where; calm=$got; said=
      for pause in ${PAUSES:-30 120}; do picture=; [ $pause = 30 ] && [ $where = out ] && [ $busy = 400 ] && picture="$w-$how-${k##*.}"
        try $how $pause $where "$picture"; case $got in *P\[*) r=P;; "$calm") r=R;; *kaki*|*KAKI*) r=L;; *) r='?';; esac; sum+=$r; said+="  $pause ms: $r $([ $r = R ] || echo "$got")"; done
      echo "  $busy ms, $name, ${WHAT[how]}, $([ $where = in ] && echo 'a field had the keyboard' || echo 'no field had it'), at leisure: $calm |$said"; done; done; done; done
  echo "  $w in all: $(fold -w1 <<< "$sum" | sort | uniq -c | awk '{printf "%s %s, ", $1, $2}')"
  pick $L.ABC; case $w in safari) pkill -x Safari;; chrome) pkill -f 'Google Chrome'; sleep 1; rm -rf /tmp/c-me;; *) hands key 12 cmd wait 1500; pkill -x hemo;; esac; sleep 1.5; done
rm -rf /tmp/m "$H"; true
