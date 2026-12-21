#!/bin/zsh
set -eu
temp=$(mktemp -d /tmp/Federfuchs-self.XXXXXXXX)
trap 'rm -rf "$temp"' EXIT
APP_STORE="$temp/save.json" "${APP_BIN:-$HOME/Applications/Federfuchs.app/Contents/MacOS/Federfuchs}" --selftest
