#!/bin/bash
P=.github/probe; part() { [[ " ${PARTS:-contrast still sdk arc moves} " == *" $1 "* ]]; }; parts=$PARTS; unset PARTS
PARTS=$parts; part contrast && (unset PARTS; CONFIGS='2:light:top:1100:contrast 2:dark:side:1100:contrast' ONLY='tabs sheets settings plugin' bash $P/look9.sh)
part still && (unset PARTS; CONFIGS='2:light:side:1100:still 2:dark:top:1100:still' ONLY='tabs settings' bash $P/look9.sh)
part sdk && (unset PARTS; SDK=26.0 CONFIGS='2:light:top:1100 2:dark:side:1100' ONLY='tabs sheets' bash $P/look9.sh)
part arc && (unset PARTS; LOOKS='light dark' bash $P/arc9.sh)
part moves && (unset PARTS; WHO=trial STILL=true ROUNDS=1 TIMES=10 bash $P/moves9.sh)
true
