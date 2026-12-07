#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/build.sh
app="$PWD/.build/CopyPath.app"
version=$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$app/Contents/Info.plist")
architecture=$(uname -m)
name="CopyPath-${version}-${architecture}.dmg"
mkdir -p dist
staging=$(mktemp -d "$PWD/.build/package.XXXXXX")
trap 'rm -rf "$staging"' EXIT
/usr/bin/ditto "$app" "$staging/CopyPath.app"
ln -s /Applications "$staging/Applications"
cp docs/INSTALL.zh-CN.txt "$staging/安装说明.txt"
/usr/bin/hdiutil create -volname "CopyPath $version" -srcfolder "$staging" \
    -format UDZO -ov "$PWD/dist/$name"
/usr/bin/hdiutil verify "$PWD/dist/$name"
(
    cd dist
    /usr/bin/shasum -a 256 "$name" > SHA256SUMS.txt
    printf 'version=%s\narchitecture=%s\nsource=%s\nsigning=ad-hoc\nnotarized=false\n' \
        "$version" "$architecture" "$(cat "$app/Contents/Resources/SourceRevision.txt")" > BUILD-INFO.txt
)
printf '打包完成：%s/dist/%s\n' "$PWD" "$name"
