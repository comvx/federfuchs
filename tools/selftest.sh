#!/bin/zsh
# Runs the in-app self-test against a fresh store in /tmp. Exit code 0 when every check passed.
set -u
rm -rf ~/Library/Saved\ Application\ State/com.federfuchs.desktop.savedState
store=/tmp/Federfuchs-self.store
rm -f $store $store-shm $store-wal
APP_STORE=$store ~/Applications/Federfuchs.app/Contents/MacOS/Federfuchs --selftest
