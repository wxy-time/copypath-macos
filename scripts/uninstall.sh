#!/bin/bash
set -euo pipefail
app="$HOME/Applications/CopyPath.app"
if [[ ! -d "$app" ]]; then
    printf '未安装 CopyPath。\n'
    exit 0
fi
identifier=$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$app/Contents/Info.plist")
[[ "$identifier" == "local.wxy.CopyPath" ]] || { printf '目标不是 CopyPath，停止卸载。\n' >&2; exit 1; }
"$app/Contents/MacOS/CopyPath" --unregister-login
/usr/bin/pkill -f "^$app/Contents/MacOS/CopyPath$" || true
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$app"
rm -r "$app"
/usr/bin/defaults delete local.wxy.CopyPath 2>/dev/null || true
/System/Library/CoreServices/pbs -update
printf '已卸载 CopyPath，并关闭开机自启。\n'
