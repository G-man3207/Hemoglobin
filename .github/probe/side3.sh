#!/bin/bash
. .github/mac-tools.sh; set +u
P=.github/probe; swiftc -o /tmp/walk $P/walk.swift 2>&1 | grep error; csrutil status
go() { hands key 37 cmd wait 300 type "$1" key 36 wait ${2:-1800}; }
make_app; rm -rf "$HOME/Library/Application Support/hemo"; open out/Hemoglobin.app; sleep 5; events "set position of window 1 of $US to {25, 40}"; events "set size of window 1 of $US to {973, 653}"; sleep 1; go http://127.0.0.1:8765/second.html
/tmp/walk children; hands key 1 cmd shift wait 1200 key 1 cmd shift wait 1500; pid=$(pgrep -f 'hemo --cocoa' | head -1); echo "process $pid"
printf '%s\n' 'breakpoint set -n objc_exception_throw' 'continue' 'po $x0' 'po (id)[(id)$x0 reason]' 'po (id)[(id)$x0 userInfo]' 'bt 40' 'breakpoint delete -f' 'detach' 'quit' > /tmp/catch.lldb
(sudo lldb -p $pid --batch -s /tmp/catch.lldb > out/lldb.txt 2>&1) & sleep 12; /tmp/walk children; sleep 10; cut -c1-260 out/lldb.txt | tail -70
hands key 12 cmd wait 2500; rm -rf out/Hemoglobin.app; true
