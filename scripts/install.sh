#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/build.sh
app="$HOME/Applications/CopyPath.app"
if [[ -e "$app" ]]; then
    identifier=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Contents/Info.plist")
    [[ "$identifier" == "local.wxy.CopyPath" ]] || { printf '目标位置已存在其他应用，停止安装。\n' >&2; exit 1; }
    /usr/bin/pkill -f "^$app/Contents/MacOS/CopyPath$" || true
fi
mkdir -p "$HOME/Applications"
/usr/bin/ditto .build/CopyPath.app "$app"
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$app"
/System/Library/CoreServices/pbs -update
/usr/bin/open "$app"
printf '已安装并启动：%s\n' "$app"
