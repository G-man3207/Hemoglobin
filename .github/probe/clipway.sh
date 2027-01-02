#!/bin/bash
mkdir -p out; P=.github/probe; sw_vers -productVersion; cc -O1 -fobjc-arc -framework Cocoa -o /tmp/clipway $P/clipway.m 2>&1 | grep -A3 error
for on in NO YES; do echo "=== turned on: $on"; perl -e 'alarm shift; exec @ARGV' 150 /tmp/clipway -EnablePasteboardPrivacyDeveloperPreview $on; done
true
