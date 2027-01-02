#!/bin/bash
mkdir -p out; sw_vers -productVersion; swiftc -O -o /tmp/ctpaths .github/probe/ctpaths.swift 2>&1 | grep error; /tmp/ctpaths > /tmp/paths.json 2> /tmp/said.txt; cut -c1-500 /tmp/said.txt; ls -l /tmp/paths.json
F=$(sed -n 's/^FILE //p' /tmp/said.txt); ls -l "$F"; perl -e 'alarm 900; exec @ARGV' python3 .github/probe/hvgl.py "$F" /tmp/paths.json 2>&1 | cut -c1-1600; true
