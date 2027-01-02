#!/bin/bash
bash .github/probe/packas.sh; cp out/Hemoglobin-macos-arm64.zip /tmp/trial.zip; mkdir -p out/zip; mv out/*.zip out/zip/
MOST=3000 MISSES=${MISSES:-1} WHERE=${WHERE:-full} N=${N:-300} WHO=trial bash .github/probe/all.sh fulltabs
