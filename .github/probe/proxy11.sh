#!/bin/bash
set +u; P=$PWD/.github/probe; sw_vers -productVersion; rm -rf /tmp/m /tmp/ca; mkdir /tmp/m /tmp/ca; ditto -xk /tmp/${WHO:-trial}.zip /tmp/m; A=/tmp/m/Hemoglobin.app/Contents/MacOS/hemo; $A --version; unset https_proxy http_proxy all_proxy HTTPS_PROXY HTTP_PROXY ALL_PROXY
Y=$(for p in python3 /opt/homebrew/bin/python3 /opt/homebrew/bin/python3.1*; do "$p" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2> /dev/null && { echo "$p"; break; }; done); echo "  $($Y --version), $(openssl version)"
go() { echo "--- $1"; (cd /tmp/ca && perl -e 'alarm 240; exec @ARGV' "$Y" -IBu "$P/bridge11.py" $A $1 2>&1 | tail -${2:-25}); }
go portable; go make; go before
sudo security authorizationdb write com.apple.trust-settings.admin allow 2>&1 | head -2  # or macOS asks in a window, and waits
for f in proxy site; do perl -e 'alarm 30; exec @ARGV' sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain /tmp/ca/$f.pem && echo "  $f is trusted"; done; go after
for f in proxy site; do perl -e 'alarm 30; exec @ARGV' sudo security remove-trusted-cert -d /tmp/ca/$f.pem; done; echo '--- and no longer trusted'; go before
ls ~/Library/Logs/DiagnosticReports 2> /dev/null | grep -i hemo; rm -rf /tmp/m /tmp/ca; true
