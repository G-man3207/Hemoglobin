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
    needs='glibc 2.34 or later' app= loader=
    case "$(uname -sm)" in
        'Linux x86_64') file=hemoglobin-linux-x86_64.tar.gz loader=/lib64/ld-linux-x86-64.so.2
            case $(LC_ALL=C "$loader" --help 2>/dev/null) in
                *'x86-64-v3 (supported'*) ;;
                *x86-64-v3*) echo "Hemoglobin can't run on this processor. It needs AVX2 and BMI2, which most computers have since about 2015." >&2; exit 1 ;;
            esac ;;
        'Linux aarch64') file=hemoglobin-linux-aarch64.tar.gz loader=/lib/ld-linux-aarch64.so.1 ;;
        'Darwin arm64') file=Hemoglobin-macos-arm64.zip app=Hemoglobin.app/Contents/MacOS needs='macOS 15 or later' ;;
        *) stop 'So far there are only builds for Linux on x86-64 and arm64, and for Macs with a chip of Apple.' ;;
    esac
    [ -z "$loader" ] || [ -x "$loader" ] || stop "It needs $needs. The loader $loader is missing."
    if [ -n "$app" ]; then
        new=$(mktemp -d)
    else
        # /tmp may not run programs. On another disk mv could leave half a browser in place of the old one.
        mkdir -p "$to/bin"
        new=$(mktemp -d "$to/bin/.hemo.XXXXXXXX")
    fi
    trap 'rm -rf "$new"' EXIT
    [ -n "$app" ] || trap 'exit 1' HUP INT TERM
    curl -fL --progress-bar -o "$new/file" "https://github.com/G-man3207/Hemoglobin/releases/latest/download/$file" || stop 'The download failed.'
    curl -fsSL -o "$new/SHA256SUMS" "https://github.com/G-man3207/Hemoglobin/releases/latest/download/SHA256SUMS" || stop 'The list of sums failed.'
    want=$(awk -v f="$file" '$2 == f { print $1 }' "$new/SHA256SUMS")
    [ ${#want} -eq 64 ] || stop 'The list of sums has no sum for this file.'
    if command -v sha256sum > /dev/null 2>&1; then have=$(sha256sum "$new/file" | awk '{ print $1 }'); else have=$(shasum -a 256 "$new/file" | awk '{ print $1 }'); fi
    [ "$have" = "$want" ] || stop 'The file is not the one that its sum says.'
    tar -xf "$new/file" -C "$new"
    version=$("$new/${app:-bin}/hemo" --version) || stop "It does not run here. It needs $needs."
    # A browser that is running keeps the file that it was started from.
    if [ -n "$app" ]; then
        mkdir -p "$to/bin"
        apps=${PREFIX:-$HOME}/Applications
        mkdir -p "$apps"
        [ ! -e "$apps/Hemoglobin.app" ] || mv "$apps/Hemoglobin.app" "$new/old"
        mv "$new/Hemoglobin.app" "$apps/"
        # And the app around it, until it ends: without that macOS no longer shows its windows to programs that move or read them. The next start takes the folder away.
        for own in "$HOME/Library/Caches/hemo/running"/*; do ! kill -0 "${own##*/}" 2> /dev/null || mv "$new/old" "$own/old" 2> /dev/null || true; done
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
