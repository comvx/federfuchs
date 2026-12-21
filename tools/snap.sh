#!/bin/zsh
set -eu
temp=$(mktemp -d /tmp/Federfuchs-snap.XXXXXXXX)
trap 'rm -rf "$temp"' EXIT
APP_STORE="$temp/save.json" APP_SNAPSHOT="${APP_SNAPSHOT:-/tmp/Federfuchs-shots}" "${APP_BIN:-$HOME/Applications/Federfuchs.app/Contents/MacOS/Federfuchs}" "$@"
