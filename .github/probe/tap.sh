#!/bin/bash
. .github/mac-tools.sh; set +u; swiftc -o /tmp/things .github/mac-things.swift 2>&1 | grep error; export HOMEBREW_NO_ENV_HINTS=1
pkill hemo; rm -rf ~/Applications/Hemoglobin.app /Applications/Hemoglobin.app ~/.local/bin/hemo "$HOME/Library/Application Support/hemo"
time brew install --cask g-man3207/tap/hemoglobin 2>&1 | tail -16
xattr /Applications/Hemoglobin.app | grep -c quarantine; which hemo; hemo --version; open /Applications/Hemoglobin.app; echo "open: $?"; sleep 7; echo "  its window: $(events "get name of every window of $US")"; ps -axo pid,command | grep '[h]emo' | cut -c1-100; shot tap; /tmp/things tree 4 | grep -i AXButton | head -4
hands key 12 cmd wait 2500; brew uninstall --zap --cask hemoglobin 2>&1 | tail -6; ls -d /Applications/Hemoglobin.app "$HOME/Library/Application Support/hemo" ~/Library/Caches/hemo 2>&1 | tail -3; which hemo || echo 'no hemo any more'; echo "so many are left: $(pgrep hemo | wc -l)"
