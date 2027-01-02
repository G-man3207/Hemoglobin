#!/bin/bash
echo "=== swapfs"; sw_vers | tail -2; cc -O1 -w -o /tmp/swapfs .github/probe/swapfs.c || exit 1
for fs in APFS HFS+ ExFAT 'MS-DOS FAT32' 'MS-DOS FAT16'; do rm -f /tmp/x.dmg; hdiutil create -quiet -size 64m -fs "$fs" -volname SWAPS /tmp/x.dmg || { echo "  $fs: no image"; continue; }
  hdiutil attach -quiet /tmp/x.dmg; d=/Volumes/SWAPS; echo "  --- $fs"; /tmp/swapfs $d; hdiutil detach -quiet $d; hdiutil attach -quiet /tmp/x.dmg; echo "    in again: $(ls -i $d | grep sea | tr -s ' \n' ' ')"; hdiutil detach -quiet $d; done
echo "=== swapfs ended: 0"; mkdir -p out; date > out/date.txt
