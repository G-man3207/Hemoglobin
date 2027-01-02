#!/bin/bash
# inside.sh SEED SEED MINUTES: as root in a container with another GNOME than the machine has, which lends it the bus and the logins of its own system: the desktop's packages, then both testers as the one to whom this folder belongs
export DEBIAN_FRONTEND=noninteractive
# Xwayland of GNOME 48 wants to write there, and nobody made it in a container.
mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix
# GNOME 50 writes and reads pictures with the programs of glycin: without them each one is an empty file.
. trial/desktop.sh
u=$(stat -c %u .); getent passwd "$u" > /dev/null || useradd -m -u "$u" tester; n=$(getent passwd "$u" | cut -d: -f1); echo "### inside: $(. /etc/os-release; echo "$PRETTY_NAME"), $([ "$DESK" = kwin ] && kwin_wayland --version 2> /dev/null || gnome-shell --version), modes: $(ls /usr/share/gnome-shell/modes 2> /dev/null | tr "\n" " "), extensions: $(ls /usr/share/gnome-shell/extensions 2> /dev/null | tr "\n" " ")"
for s in "$1" "$2"; do (runuser -u "$n" -- env HOME="/home/$n" python3 trial/monkey.py x/bin/hemo "$s" "$3" > "said-$s" 2>&1; echo $? > "is-$s") & done; wait
# Once as it is, which takes a second, and then with the names of what GNOME is made of: gdb by itself asks for those of 250 libraries, and was not through after 15 minutes.
look() { gdb -batch -iex 'set debuginfod enabled off' -ex 'bt 45' /usr/bin/gnome-shell "$1" 2>&1 | grep -a '^#\|signal\|terminated' | head -50 | cut -c1-260 | sed "s/^/### GNOME $2: /"; }
for c in cores/*; do [ -s "$c" ] || continue; echo "### CORE $c $(du -m "$c" | cut -f1) MB"; command -v gdb > /dev/null && command -v debuginfod-find > /dev/null || get gdb ca-certificates binutils $(command -v dnf > /dev/null 2>&1 && echo elfutils-debuginfod-client || command -v pacman > /dev/null 2>&1 && echo debuginfod || echo debuginfod) > /dev/null 2>&1; look "$c" bare
  export HOME=/root DEBUGINFOD_URLS="$BUGS"
  for f in /usr/bin/gnome-shell $(ls /usr/lib/*/mutter-*/*.so* /usr/lib*/mutter-*/*.so* /usr/lib*/gnome-shell/*.so* /usr/lib/*/libmutter-*.so* /usr/lib*/libmutter-*.so* /usr/lib/*/libg{lib,object}-2.0.so.0 /usr/lib*/libg{lib,object}-2.0.so.0 2> /dev/null); do [ -L "$f" ] && [ -e "$(readlink -f "$f")" ] && f=$(readlink -f "$f"); b=$(readelf -n "$f" 2> /dev/null | awk '/Build ID/ {print $3}'); [ -n "$b" ] || continue; d=/usr/lib/debug/.build-id/${b:0:2}; [ -e "$d/${b:2}.debug" ] && continue; mkdir -p "$d"; g=$(timeout 90 debuginfod-find debuginfo "$b" 2> /dev/null) && cp "$g" "$d/${b:2}.debug"; done
  look "$c" named; done
