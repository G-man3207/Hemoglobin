#!/bin/bash
mkdir -p out; (for i in 1 2 3 4 5 6 7 8; do sleep 12; screencapture -C -x out/at-$((i * 12)).png; done) &
set -x; export WARM=5 MEASURE=5 SCENES="behind:timer quiet"; . .github/probe/rest.sh
