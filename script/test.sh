#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

developer="$(xcode-select -p)"
frameworks="$developer/Library/Developer/Frameworks"
if [[ -d "$frameworks/Testing.framework" ]]; then
  # The standalone Command Line Tools ship Swift Testing outside SwiftPM's search paths.
  exec swift test --disable-xctest --enable-swift-testing \
    -Xswiftc "-F$frameworks" \
    -Xswiftc -plugin-path -Xswiftc "$developer/usr/lib/swift/host/plugins/testing" \
    -Xlinker -rpath -Xlinker "$frameworks" \
    -Xlinker -rpath -Xlinker "$developer/Library/Developer/usr/lib" "$@"
fi
exec swift test "$@"
