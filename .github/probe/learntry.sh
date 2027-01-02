#!/bin/bash
. .github/mac-tools.sh; set +u; P=$PWD/.github/probe; which ffmpeg > /dev/null || HOMEBREW_NO_AUTO_UPDATE=1 brew install -q ffmpeg > /dev/null 2>&1; make_app; K=$PWD/kit/learn; mkdir -p $K; cp $P/learnmac.sh $K/learn.sh; cp $P/learnfilms.html $K/films.html; ditto out/Hemoglobin.app $K/Hemoglobin.app
f() { ffmpeg -v error -nostdin -y "$@" 2>&1 | grep -v Svt | head -3; }; S='testsrc2=r=30:d=3'
f -f lavfi -i $S:s=1280x704 -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=15 -tag:v hvc1 -pix_fmt yuv420p -an $K/hevc.mp4
f -f lavfi -i $S:s=1280x688 -c:v libx265 -preset ultrafast -x265-params log-level=error:keyint=15 -tag:v hvc1 -pix_fmt yuv420p10le -color_primaries bt2020 -color_trc arib-std-b67 -colorspace bt2020nc -an $K/hevc10.mp4
curl -fsSL -m 90 -o $K/iphone.mov https://fate-suite.ffmpeg.org/hevc/dv84.mov
(cd kit; ditto -ck --keepParent learn ../out/learn.zip); ls -la out/learn.zip $K; rm -rf /tmp/hemo-kit; ditto -xk out/learn.zip /tmp/hemo-kit; rm -rf out/Hemoglobin.app
echo '--- as it is'; date +%T; bash /tmp/hemo-kit/learn/learn.sh & w=$!; for i in 1 2 3; do sleep 4; screencapture -x out/learn-$i.png; done; wait $w; date +%T; echo "on the clipboard: $(pbpaste | wc -l) lines, $(pbpaste | grep ANSWER)"
for take in '(deny syscall-unix (syscall-number 374 375))' '(deny mach-per-user-lookup iokit* sysctl* syscall-unix (syscall-number 363 369 374 375 396 397 202))'; do echo "--- with less: $take"; BASE=$take bash /tmp/hemo-kit/learn/learn.sh; date +%T; done; echo "so many are left: $(pgrep -x hemo | wc -l)"; true
