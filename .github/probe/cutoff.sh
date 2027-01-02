#!/bin/bash
sw_vers | sed -n 2p; python3 .github/probe/cutoff.py; true
