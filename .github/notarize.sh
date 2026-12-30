#!/bin/sh
# Signs the app in a zip with a Developer ID and has Apple look through it, so that it also opens for those who got it with a browser.
#
#     sh .github/notarize.sh Hemoglobin-macos-arm64.zip
#
# The environment has MACOS_CERTIFICATE, a .p12 file with "Developer ID Application" and its key in base64, MACOS_CERTIFICATE_PASSWORD, and of a key
# for the API of App Store Connect APPLE_API_KEY, the text of its .p8 file, APPLE_API_KEY_ID and APPLE_API_ISSUER.
set -eu
zip=$1
work=$(mktemp -d)
keys=$work/keys.keychain-db
app=$work/Hemoglobin.app
trap 'security delete-keychain "$keys" 2> /dev/null || true; rm -rf "$work"' EXIT
ditto -x -k "$zip" "$work"

printf '%s' "$MACOS_CERTIFICATE" | base64 -D > "$work/id.p12"
printf '%s\n' "$APPLE_API_KEY" > "$work/key.p8"
password=$(uuidgen)
security create-keychain -p "$password" "$keys"
security unlock-keychain -p "$password" "$keys"
security import "$work/id.p12" -k "$keys" -f pkcs12 -P "$MACOS_CERTIFICATE_PASSWORD" -T /usr/bin/codesign
# Otherwise a window asks whether codesign may use the key.
security set-key-partition-list -S apple-tool:,apple: -s -k "$password" "$keys" > /dev/null
# codesign looks for the certificates between it and Apple's root in these.
security list-keychains -d user -s "$keys" login.keychain-db
id=$(security find-identity -p codesigning "$keys" | sed -n 's/.*) \([0-9A-F]*\) "Developer ID Application: .*/\1/p' | head -1)
[ -n "$id" ] || { echo 'MACOS_CERTIFICATE has no "Developer ID Application" with its key' >&2; exit 1; }

# Each keeps the rights that it was packed with: camera and microphone has only the small app. The big one vouches for what lies in it, so it comes last.
for what in "$app/Contents/Resources/calls/Hemoglobin.app" "$app"; do codesign --force --sign "$id" --options runtime --preserve-metadata=entitlements --timestamp "$what"; done
rm "$zip"
ditto -c -k --norsrc --keepParent "$app" "$zip"
xcrun notarytool submit "$zip" --key "$work/key.p8" --key-id "$APPLE_API_KEY_ID" --issuer "$APPLE_API_ISSUER" --wait > "$work/said" 2>&1 || { cat "$work/said"; exit 1; }
cat "$work/said"
# With the ticket in the app nobody has to ask Apple when it opens for the first time. There is none if Apple didn't like something, and then this
# says what.
xcrun stapler staple "$app" || {
    xcrun notarytool log "$(sed -n 's/^ *id: //p' "$work/said" | head -1)" --key "$work/key.p8" --key-id "$APPLE_API_KEY_ID" --issuer "$APPLE_API_ISSUER"
    exit 1
}
spctl --assess --type execute -vv "$app"
rm "$zip"
ditto -c -k --norsrc --keepParent "$app" "$zip"
