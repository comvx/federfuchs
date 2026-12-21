#!/bin/zsh
# The app can exit cleanly in the middle of a test. Require an end marker too.
set -euo pipefail
temp=$(mktemp -d /tmp/Federfuchs-self.XXXXXXXX)
trap 'rm -rf "$temp"' EXIT
export APP_STORE="$temp/save.json"
binary="${APP_BIN:-$HOME/Applications/Federfuchs.app/Contents/MacOS/Federfuchs}"
run_checks() {
  "$binary" --selftest "$@" | tee "$temp/result.log"
  grep -qx 'SELFTEST complete' "$temp/result.log" || { echo 'FAIL app quit early'; exit 1; }
}
run_checks
run_checks --verify-relaunch
