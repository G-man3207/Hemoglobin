#!/bin/sh
# Puts the newest release of Hemoglobin into ~/.local, or wherever PREFIX says, and on a Mac the app into ~/Applications. The same line again
# updates it.
#
#     curl -fsSL https://raw.githubusercontent.com/G-man3207/Hemoglobin/main/install.sh | sh
set -eu

stop() {
    echo "Hemoglobin: $1" >&2
    exit 1
}

# In a function, so that nothing runs of a script that arrived in part.
main() {
    to=${PREFIX:-$HOME/.local}
    needs='glibc 2.34 or later' app=
    case "$(uname -sm)" in
        'Linux x86_64') file=hemoglobin-linux-x86_64.tar.gz; grep -qw avx2 /proc/cpuinfo || stop 'It needs a processor with AVX2, as those since 2015 have it.' ;;
        'Linux aarch64') file=hemoglobin-linux-aarch64.tar.gz ;;
        'Darwin arm64') file=Hemoglobin-macos-arm64.zip app=Hemoglobin.app/Contents/MacOS needs='macOS 15 or later' ;;
        *) stop 'So far there are only builds for Linux on x86-64 and arm64, and for Macs with a chip of Apple.' ;;
    esac
    new=$(mktemp -d)
    trap 'rm -rf "$new"' EXIT
    curl -fL --progress-bar -o "$new/file" "https://github.com/G-man3207/Hemoglobin/releases/latest/download/$file" || stop 'The download failed.'
    tar -xf "$new/file" -C "$new"
    version=$("$new/${app:-bin}/hemo" --version) || stop "It does not run here. It needs $needs."
    mkdir -p "$to/bin"
    # A browser that is running keeps the file that it was started from.
    if [ -n "$app" ]; then
        apps=${PREFIX:-$HOME}/Applications
        mkdir -p "$apps"
        [ ! -e "$apps/Hemoglobin.app" ] || mv "$apps/Hemoglobin.app" "$new/old"
        mv "$new/Hemoglobin.app" "$apps/"
        # Otherwise it takes macOS a while to come across it, and until then no link and no name leads there.
        /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$apps/Hemoglobin.app" 2> /dev/null || true
        ln -sf "$apps/$app/hemo" "$to/bin/hemo"
        echo "$version: Hemoglobin is in $apps, and hemo in $to/bin."
    else
        mv -f "$new/bin/hemo" "$to/bin/"
        cp -R "$new/share" "$to/"
        # Desktops don't show a program that they can't find, and few have this folder in the PATH that they were started with.
        # Quotes only where it has to have them: xdg-settings doesn't find a program in quotes, so it could never open links.
        case $to in *[!A-Za-z0-9/._-]*) q='"' ;; *) q= ;; esac
        sed "s|^Exec=hemo|Exec=$q$to/bin/hemo$q|" "$new/share/applications/hemoglobin.desktop" > "$to/share/applications/hemoglobin.desktop"
        ! command -v update-desktop-database > /dev/null || update-desktop-database -q "$to/share/applications" || true
        echo "$version is in $to/bin."
    fi
    case ":$PATH:" in
        *":$to/bin:"*) run=hemo ;;
        *) run=$to/bin/hemo; echo "That folder isn't in your PATH yet: export PATH=\"$to/bin:\$PATH\"" ;;
    esac
    echo "Run \"$run\" for the window, or \"$run help\" for what agents and scripts can do."
}

main
