#!/bin/bash
. .github/mac-tools.sh; set +u; python3 -c 'import PIL' 2>/dev/null || perl -e 'alarm 90; exec @ARGV' pip3 install -q --only-binary :all: --break-system-packages pillow 2>&1 | tail -1; C='/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; make_app
S=${SITES:-https://en.wikipedia.org/wiki/Tea https://github.com/torvalds/linux https://www.apple.com/ https://news.ycombinator.com/ https://developer.mozilla.org/en-US/docs/Web/CSS https://duckduckgo.com/?q=tea https://www.bbc.com/news https://www.w3schools.com/html/html_forms.asp https://getbootstrap.com/docs/5.3/forms/overview/ https://docs.python.org/3/library/functions.html https://www.theguardian.com/international https://stripe.com/ https://www.notion.com/ https://zh.wikipedia.org/}
for who in ours chrome; do
  case $who in ours) p=hemo; rm -rf "$HOME/Library/Application Support/hemo"; open $PWD/out/Hemoglobin.app; sleep 5;; chrome) p='Google Chrome'; ("$C" --user-data-dir=/tmp/c-sites --no-first-run --no-default-browser-check --disable-search-engine-choice-screen "http://127.0.0.1:8765/second.html" > /dev/null 2>&1 < /dev/null) & sleep 10;; esac
  W="window 1 of (first process whose name is \"$p\" and background only is false)"; events "set frontmost of process \"$p\" to true" > /dev/null; events "set position of $W to {0, 26}" > /dev/null; events "set size of $W to {1024, 730}" > /dev/null; sleep 1; n=0
  for u in $S; do n=$((n + 1)); hands key 37 cmd wait 400 type "$u" key 36 wait 9000 move 1000 740 wait 300; screencapture -x -t png /tmp/$who-$n.png; [ $who = ours ] && echo "  $n $u: $(events "get name of $W" | cut -c1-90)"; done
  case $who in ours) hands key 12 cmd;; chrome) pkill -f 'Google Chrome';; esac; sleep 3
done
python3 -c 'import PIL' 2>/dev/null || for f in /tmp/ours-*.png /tmp/chrome-*.png; do sips -s format jpeg $f --out out/$(basename ${f%.png}).jpg > /dev/null; done
python3 - <<'P'
import glob, os
from PIL import Image
for n in range(1, 40):
    if not os.path.exists(f'/tmp/ours-{n}.png'): break
    a, b = (Image.open(f'/tmp/{w}-{n}.png').convert('RGB') for w in ('ours', 'chrome')); s = Image.new('RGB', (a.size[0] * 2 + 8, a.size[1]), 'red'); s.paste(a, (0, 0)); s.paste(b, (a.size[0] + 8, 0)); s.save(f'out/pair-{n:02d}.jpg', quality=82)
P
rm -rf out/Hemoglobin.app; true
