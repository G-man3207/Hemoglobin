#!/bin/bash
[ -f /tmp/trial.zip ] || [ ! -f hemo ] || bash -c '. .github/mac-tools.sh; make_app; ditto -ck --keepParent out/Hemoglobin.app /tmp/trial.zip; rm -rf out/Hemoglobin.app' > /dev/null 2>&1
[ -f /tmp/trial.zip ] && echo 'make_app() { rm -rf out/Hemoglobin.app; ditto -xk /tmp/trial.zip out; }' >> .github/mac-tools.sh
sudo -n xattr -dr com.apple.quarantine '/Applications/Google Chrome.app' 2>/dev/null
for s in "$@"; do echo "=== $s"; M=${MOST:-900}; case $s in rest0) M=240;; rest*|race*) M=2200;; esac; perl -e 'alarm shift; exec @ARGV' $M bash .github/probe/$s.sh; echo "=== $s ended: $?"; pkill hemo; rm -rf out/*.app; mkdir -p out/$s; mv out/*.* out/$s/ 2>/dev/null; done
true
