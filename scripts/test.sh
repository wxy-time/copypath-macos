#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build
/usr/bin/plutil -lint Info.plist
for script in scripts/*.sh; do /bin/bash -n "$script"; done
xcrun swiftc -swift-version 5 -target "$(uname -m)-apple-macosx13.0" \
    Sources/PathService.swift Tests/PathServiceTests.swift \
    -framework AppKit -o .build/PathServiceTests
.build/PathServiceTests
if [[ "${1:-}" == "--installed" ]]; then
    xcrun swiftc -parse-as-library -swift-version 5 Tests/ServiceSmoke.swift \
        -framework AppKit -o .build/ServiceSmoke
    .build/ServiceSmoke
fi
