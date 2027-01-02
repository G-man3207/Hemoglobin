#!/bin/bash
# In fedora:45 as root its own fonts (the group that Workstation installs), in archlinux those of noto-fonts, then the page of letters in each build and in Chromium
if command -v pacman > /dev/null; then pacman -Syu --noconfirm --needed noto-fonts noto-fonts-cjk noto-fonts-emoji fontconfig python chromium procps-ng util-linux > dnf.txt 2>&1 || tail -5 dnf.txt
else dnf -y -q install '@fonts' google-noto-sans-math-fonts fontconfig python3 chromium-headless util-linux procps-ng > dnf.txt 2>&1 || tail -5 dnf.txt; fi; . /etc/os-release; echo "### $PRETTY_NAME, $(fc-list | wc -l) fonts, math: $(fc-list | grep -ic 'sansmath'), fc-match sans:lang=ar: $(fc-match sans:lang=ar | cut -c1-60)"; findmnt -n /usr/share/fonts
python3 trial/letters.py letters.html code.html; (python3 -m http.server 8000 > /dev/null 2>&1 &); sleep 1; useradd -m t; mkdir -p shots; chmod 777 shots
for w in x-*; do runuser -u t -- env HOME=/home/t "$PWD/$w/bin/hemo" --once --size 2500x1900 open http://127.0.0.1:8000/letters.html then screenshot "$PWD/shots/${w#x-}.png" > /dev/null 2>&1; echo "### ${w#x-}: $($w/bin/hemo --version) $(ls -la shots/${w#x-}.png | awk '{print $5}') bytes"; runuser -u t -- env HOME=/home/t "$PWD/$w/bin/hemo" --once open http://127.0.0.1:8000/code.html then eval 'document.getElementById("out").textContent' > "shots/${w#x-}-code.txt" 2>&1; rm -rf /home/t/.cache/hemo; done
$(ls /usr/lib64/chromium-browser/headless_shell /usr/bin/chromium-browser /usr/bin/headless_shell /usr/bin/chromium 2> /dev/null | head -1) --headless --no-sandbox --disable-gpu --hide-scrollbars --window-size=2500,1900 --screenshot="$PWD/shots/chromium.png" http://127.0.0.1:8000/letters.html 2>&1 | tail -1
$(ls /usr/lib64/chromium-browser/headless_shell /usr/bin/chromium-browser /usr/bin/headless_shell /usr/bin/chromium 2> /dev/null | head -1) --headless --no-sandbox --disable-gpu --dump-dom http://127.0.0.1:8000/code.html > shots/chromium-code.txt 2> /dev/null
python3 trial/code-cmp.py shots | sed 's/^/### /'
fc-list : family file | sort > shots/fonts.txt; ls -la shots
chmod -R a+rX shots
