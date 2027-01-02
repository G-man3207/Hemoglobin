#!/bin/bash
. .github/mac-tools.sh
swiftc -o /tmp/lookup .github/probe/lookup.swift 2>&1 | grep error
for with in '' none; do
  echo "--- characterIndex answers ${with:-7}"; /tmp/lookup $with > /tmp/lookup.txt 2>&1 & l=$!; sleep 3
  hands move 300 400 wait 500 key 2 cmd ctrl wait 3000; shot "look-up-native-${with:-letter}"; hands key 53; wait $l; cat /tmp/lookup.txt
done
