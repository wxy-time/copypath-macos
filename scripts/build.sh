#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
app="$PWD/.build/CopyPath.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
xcrun swiftc -O -swift-version 5 -target "$(uname -m)-apple-macosx13.0" \
    Sources/PathService.swift Sources/main.swift -o "$app/Contents/MacOS/CopyPath" \
    -framework AppKit -framework ServiceManagement
cp Info.plist "$app/Contents/Info.plist"
bash scripts/build-icons.sh
git rev-parse HEAD > "$app/Contents/Resources/SourceRevision.txt"
if [[ -n "$(git status --porcelain --untracked-files=normal -- .)" ]]; then
    printf ' (working tree modified)\n' >> "$app/Contents/Resources/SourceRevision.txt"
fi
/usr/bin/codesign --force --sign - --identifier local.wxy.CopyPath "$app"
/usr/bin/codesign --verify --strict "$app"
printf '构建完成：%s\n' "$app"
