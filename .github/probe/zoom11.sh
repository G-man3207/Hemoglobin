#!/bin/bash
set +u; P=.github/probe; sw_vers -productVersion; clang -fobjc-arc -framework Cocoa -o /tmp/zoom11 $P/zoom11.m 2>&1 | grep -A3 error; /tmp/zoom11; true
