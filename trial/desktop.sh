# desktop.sh: read by inside.sh and first-picture.sh, as root in a container: the packages of the desktop DESK (gnome, kwin, sway) and what the testers need. `get` installs more, BUGS is where this system has the names of its programs.
# The same things under the names of three systems: Ubuntu and Debian, Fedora, and Arch, where everything is the newest.
pick() { case "$DESK" in kwin) echo "$1";; sway) echo sway;; *) echo "$2";; esac; }
if command -v dnf > /dev/null 2>&1; then
  get() { dnf install -y --setopt=install_weak_deps=False "$@"; }; BUGS=https://debuginfod.fedoraproject.org/
  A=($(pick 'kwin-wayland qt6-qtdeclarative' 'gnome-shell gdk-pixbuf2 glycin-loaders bubblewrap') python3 python3-gobject dbus-daemon gsettings-desktop-schemas glib2 dejavu-sans-fonts procps-ng util-linux xorg-x11-server-Xwayland shared-mime-info adwaita-icon-theme librsvg2 mesa-dri-drivers mesa-libgbm mesa-libEGL libglvnd-egl libglvnd-gles which findutils curl ca-certificates)
elif command -v pacman > /dev/null 2>&1; then
  get() { pacman -Syu --noconfirm --needed "$@"; }; BUGS=https://debuginfod.archlinux.org
  A=($(pick 'kwin qt6-declarative' 'gnome-shell gdk-pixbuf2 glycin bubblewrap') python python-gobject dbus gsettings-desktop-schemas glib2 ttf-dejavu procps-ng util-linux xorg-xwayland shared-mime-info adwaita-icon-theme librsvg mesa which curl ca-certificates)
else
  get() { apt-get install -y --no-install-recommends "$@"; }; BUGS="https://debuginfod.ubuntu.com https://debuginfod.debian.net"; apt-get update > /dev/null 2>&1
  A=($(pick 'kwin-wayland kwin-common qml6-module-qtquick' 'gnome-shell gir1.2-gdkpixbuf-2.0') python3 python3-gi dbus dbus-daemon gsettings-desktop-schemas libglib2.0-bin fonts-dejavu-core procps util-linux xwayland shared-mime-info adwaita-icon-theme librsvg2-common curl ca-certificates $(for p in $([ "$DESK" != gnome ] || echo glycin-loaders bubblewrap gnome-shell-ubuntu-extensions); do apt-cache show $p > /dev/null 2>&1 && echo $p; done))
fi
get "${A[@]}" > apt.log 2>&1 || { echo "### NO DESKTOP: $(tail -n 3 apt.log)"; exit 1; }
