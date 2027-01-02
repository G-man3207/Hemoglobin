#!/bin/bash
sed "/^echo '--- A window'; press/,/^echo '--- A window that somebody closes'/d" .github/probe/shares.sh > /tmp/ours.sh; cp /tmp/ours.sh .github/probe/ours-now.sh; bash .github/probe/ours-now.sh
