#!/bin/zsh
set -eu
cd "${0:A:h:h}"
dev="$(xcode-select -p)/Library/Developer"
if [[ -d "$dev/Frameworks/Testing.framework" ]]; then
  swift test -Xswiftc -F"$dev/Frameworks" -Xlinker -F"$dev/Frameworks" -Xlinker -rpath -Xlinker "$dev/Frameworks" -Xlinker -rpath -Xlinker "$dev/usr/lib" --disable-xctest "$@"
else
  swift test "$@"
fi
