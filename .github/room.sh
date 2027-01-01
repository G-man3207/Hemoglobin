#!/bin/bash
# The shell of ci.yml, and where release.yml packs for Linux. One step of the compiler takes up to 15.5 GB, and these machines have 16. On 30 December 2026 it took the rest as well in every second run: the
# programs of the machine itself stood still, and after 50 minutes GitHub gave it up. In here it may have 13, and puts what is more than that into the swap for half a minute.
# `sudo` would leave nobody the right to a larger core file, and what locks a helper in needs one of a byte (processes/sandbox.blood).
exec sudo -E prlimit --core=0:unlimited systemd-run --quiet --scope -p MemoryMax=13G --uid="$(id -u)" --gid="$(id -g)" env "PATH=$PATH" "HOME=$HOME" bash -eo pipefail "$1"
