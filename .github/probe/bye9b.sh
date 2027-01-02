#!/bin/bash
. .github/mac-tools.sh; set +u; H="$HOME/Library/Application Support/hemo"; U=http://127.0.0.1:8765; A=/tmp/m/Hemoglobin.app; WHAT=${WHAT:-plain}; which=${WHO:-trial}
echo 'this agent, and who started it:'; p=$(pgrep -f hosted-compute-agent | head -1); while [ "${p:-0}" -gt 0 ]; do ps -o pid=,ppid=,sess=,user=,command= -p $p | cut -c1-160; p=$(ps -o ppid= -p $p | tr -d ' '); done; sudo launchctl list | grep -i 'hca\|hosted' | sed 's/^/  of the system: /'; launchctl list | grep -i 'hca\|hosted' | sed 's/^/  of the user: /'; echo "logs in by itself: $(sudo sysadminctl -autologin status 2>&1 | tail -1)"
cat > site/letter.html <<'PAGE'
<!doctype html><title>Letter</title><textarea id=t autofocus style="width: 600px; height: 200px"></textarea>
<script>const q = location.search; if (q !== '?plain') addEventListener('beforeunload', e => { if (q === '?guard') return e.preventDefault(); for (const end = performance.now() + 1200; performance.now() < end;); })
if (q === '?thinks') addEventListener('pagehide', () => { for (const end = performance.now() + 250; performance.now() < end;); })
setInterval(() => { document.title = `Letter${q} [${t.value}]` }, 200)</script>
PAGE
rm -rf "$H" /tmp/m; mkdir -p /tmp/m "$H/default"; echo on > "$H/default/reopens"; ditto -xk /tmp/$which.zip /tmp/m; $A/Contents/MacOS/hemo --version; open -a $A "$U/letter.html?$WHAT"; sleep 6; hands type 'words that nobody has sent' wait 500; title 'before'; hands key 45 cmd wait 1800 key 37 cmd wait 300 type "$U/second.html?the-last-one" key 36 wait 1800; title 'and the other window'; shot 'before'
(sudo log stream --style compact --predicate 'process == "loginwindow"' 2>/dev/null | perl -ne '$| = 1; next unless /requestTerminationForApp|userCanceledErr|interruptLogout:|Interrupt|exited|terminated|has quit|appDied|quitNextApp\] \|\s+appName|resum|Try|continu|ReallyLogout|logoutPhase|sessionLogout/i; s/^\S+ (\S+) .*?\] /$1 /; print "  | ", substr($_, 0, 200), $_ =~ /\n$/ && length($_) > 200 ? "\n" : ""') & sleep 3
c=$(pgrep -f -- '^hemo --cocoa' | head -1); b=$(ps -o ppid= -p $c | tr -d ' ')
perl -MTime::HiRes=time,sleep -MPOSIX=strftime -e '$| = 1; ($c, $b) = @ARGV; $was = ""; for (1 .. 3000) { $now = sprintf("windows %s, browser %s", kill(0, $c) ? "there" : "GONE", kill(0, $b) ? "there" : "GONE"); $t = time; printf("  %s.%03d %s\n", strftime("%H:%M:%S", localtime $t), ($t - int $t) * 1000, $now) if $now ne $was; $was = $now; sleep 0.01 }' $c $b &
echo "$(date +%T) and now the logout"; osascript -e 'tell application "loginwindow" to «event aevtrlgo»' 2>&1 | head -3
sleep 25; echo 'THE SESSION GOES ON'; shot 'after'; for p in loginwindow; do events "tell process \"$p\" to get {value of every static text of window 1, name of every button of window 1}" | cut -c1-400 | sed "s/^/  $p: /"; done; title 'in front'; sudo pkill log; true
