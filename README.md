# 复制路径

<img src="Assets/AppIcon.png" alt="复制路径应用图标" width="160" />

本机使用的极简 macOS 菜单栏工具。Swift + AppKit，无第三方依赖，macOS 13 及以上。

- 后台运行，只有菜单栏图标，无主窗口、无 Dock 图标。
- 首次启动默认注册登录自启，菜单栏可随时关闭。
- Finder 中右键文件或文件夹 → **服务 → 复制绝对路径**。
- 支持多选，每行一个绝对路径；保留中文、空格和特殊字符，不添加引号、不转成 `file://` URL。
- 不读取文件内容，不联网，不需要辅助功能或完全磁盘访问权限。

## 安装

### 安装包

在 [GitHub Releases](https://github.com/wxy-time/copypath-macos/releases/latest) 下载 `CopyPath-0.1.0-arm64.dmg`，将包内应用拖入“应用程序”后启动。适用于 Apple Silicon（M 系列芯片），macOS 13 及以上，无需安装开发工具。

若旧版位于 `~/Applications`，先退出应用，再直接用包内应用替换原位置的 `CopyPath.app`，避免重复安装。

安装包使用临时签名，尚未经过 Apple 公证；首次打开如被系统阻止，请先核对下载来源和 SHA256，并参阅 [Apple 官方说明](https://support.apple.com/zh-cn/102445)。

### 从源码安装

本机需有 Xcode Command Line Tools（提供 Swift 编译器），无需完整 Xcode。

```bash
git clone https://github.com/wxy-time/copypath-macos.git
cd copypath-macos
bash scripts/install.sh
```

安装到 `~/Applications/CopyPath.app`，立即启动。日后可直接双击该应用。
构建采用临时签名，尚未经过 Apple 公证。

应用图标的原始 PNG 位于 `Assets/AppIcon.png`；构建时自动生成包含普通和 Retina 尺寸的 `.icns`。菜单栏采用随系统深浅色切换的单色图标。

如果 macOS 要求允许登录启动，点菜单栏图标 → **登录项设置…**，在系统设置中允许“复制路径”。

如果服务没有立即出现在 Finder 右键菜单：在“系统设置 → 键盘 → 键盘快捷键 → 服务 → 文件和文件夹”勾选“复制绝对路径”，然后重新打开右键菜单。macOS 决定服务显示在顶层还是“服务”子菜单中。

文件名本身含换行时，也会原样复制，因此多选输出不适合被当作可靠的逐行文件清单解析。

## 验证

```bash
bash scripts/test.sh
bash scripts/build.sh
~/Applications/CopyPath.app/Contents/MacOS/CopyPath --diagnostics
bash scripts/test.sh --installed
```

测试覆盖文件路径、文件夹路径、多选、中文、空格、特殊字符和无效输入；测试使用独立剪贴板，不覆盖用户剪贴板。`--diagnostics` 显示安装位置、构建来源提交和当前登录项状态。

`--installed` 额外通过 macOS 的 `NSPerformService` 调用已注册服务，创建临时文件、文件夹和符号链接，核对系统剪贴板后恢复原内容并删除临时文件。检查期间请暂时不要复制其他内容。

手动检查：确认菜单栏出现图标且 Dock 无图标；右键一个文件、一个文件夹及多选项目，点击服务后粘贴到文本编辑器检查路径；菜单栏“开机自启”应已勾选。真正的登录自动启动需注销再登录确认。

## 卸载

安装包用户：在菜单栏取消“开机自启”，退出应用，再将安装的应用移到废纸篓。

源码安装用户：

```bash
bash scripts/uninstall.sh
```

卸载先取消登录自启，再退出应用、注销服务并删除应用及偏好设置。

## 打包

```bash
bash scripts/package.sh
```

输出当前本机架构的 DMG、`SHA256SUMS.txt` 和 `BUILD-INFO.txt` 到 `dist/`。发布包从对应的干净源码提交构建，`BUILD-INFO.txt` 与应用内 `SourceRevision.txt` 记录构建来源。

原生接口参考：[系统服务声明](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/SysServices/Articles/properties.html)、[SMAppService 登录自启](https://developer.apple.com/documentation/servicemanagement/smappservice/register())。
