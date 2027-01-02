#!/bin/bash
echo "=== cursors"; sw_vers | tail -2; mkdir -p out; clang -w -fobjc-arc -framework Cocoa -o /tmp/cursors .github/probe/cursors.m && /tmp/cursors out; echo "=== cursors ended: 0"; ls out | wc -l
