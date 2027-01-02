#!/bin/bash
bad=0; for v in KIND=quick HOLD=90 SHAKE=1 PAGE=1; do echo "  -- $v"; env $v WHERE=${WHERE:-full} N=${N:-50} MISSES=${MISSES:-2} WHO=${WHO:-trial} bash .github/probe/fulltabs.sh | cut -c1-600; done
