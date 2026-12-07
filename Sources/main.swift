import AppKit
import ServiceManagement

func loginStatus() -> String {
    switch SMAppService.mainApp.status {
    case .enabled: return "enabled"
    case .notRegistered: return "notRegistered"
    case .requiresApproval: return "requiresApproval"
    case .notFound: return "notFound"
    @unknown default: return "unknown"
    }
}

let arguments = CommandLine.arguments
if arguments.contains("--diagnostics") {
    let revisionURL = Bundle.main.url(forResource: "SourceRevision", withExtension: "txt")
    let revision = revisionURL.flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? "unknown"
    print("bundle=\(Bundle.main.bundleIdentifier ?? "unknown")")
    print("path=\(Bundle.main.bundlePath)")
    print("source=\(revision.trimmingCharacters(in: .whitespacesAndNewlines))")
    print("login=\(loginStatus())")
    exit(0)
}
if arguments.contains("--unregister-login") {
    do {
        if SMAppService.mainApp.status != .notRegistered {
            try SMAppService.mainApp.unregister()
        }
        exit(0)
    } catch {
        fputs("关闭开机自启失败：\(error.localizedDescription)\n", stderr)
        exit(1)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var statusItem: NSStatusItem!
    private let pathService = PathService()
    private let loginItem = NSMenuItem(title: "开机自启", action: #selector(toggleLogin), keyEquivalent: "")
    private var startupError: String?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.servicesProvider = pathService
        NSUpdateDynamicServices()

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "复制路径")
        statusItem.button?.toolTip = "复制路径 · 右键文件 → 服务 → 复制绝对路径"
        let menu = NSMenu()
        menu.delegate = self
        let title = NSMenuItem(title: "复制路径", action: nil, keyEquivalent: "")
        title.isEnabled = false
        menu.addItem(title)
        let hint = NSMenuItem(title: "右键文件 → 服务 → 复制绝对路径", action: nil, keyEquivalent: "")
        hint.isEnabled = false
        menu.addItem(hint)
        menu.addItem(.separator())
        loginItem.target = self
        menu.addItem(loginItem)
        let settings = NSMenuItem(title: "登录项设置…", action: #selector(openLoginSettings), keyEquivalent: "")
        settings.target = self
        menu.addItem(settings)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "退出", action: #selector(quitApp), keyEquivalent: "q")
        quit.target = self
        menu.addItem(quit)
        statusItem.menu = menu

        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "hasConfiguredLogin") {
            defaults.set(true, forKey: "hasConfiguredLogin")
            let status = SMAppService.mainApp.status
            if status != .enabled && status != .requiresApproval {
                do { try SMAppService.mainApp.register() }
                catch { startupError = error.localizedDescription }
            }
        }
        updateLoginItem()
    }

    func menuNeedsUpdate(_ menu: NSMenu) { updateLoginItem() }

    private func updateLoginItem() {
        let status = SMAppService.mainApp.status
        loginItem.state = status == .enabled ? .on : .off
        if status == .requiresApproval {
            loginItem.title = "开机自启（待系统允许…）"
        } else if startupError != nil {
            loginItem.title = "开机自启（启用失败，点击重试）"
        } else {
            loginItem.title = "开机自启"
        }
        loginItem.toolTip = startupError
    }

    @objc private func toggleLogin() {
        if SMAppService.mainApp.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
            return
        }
        do {
            if SMAppService.mainApp.status == .enabled {
                try SMAppService.mainApp.unregister()
            } else {
                try SMAppService.mainApp.register()
            }
            startupError = nil
        } catch {
            startupError = error.localizedDescription
            let alert = NSAlert()
            alert.messageText = "无法修改开机自启"
            alert.informativeText = error.localizedDescription
            alert.runModal()
        }
        updateLoginItem()
    }

    @objc private func openLoginSettings() { SMAppService.openSystemSettingsLoginItems() }
    @objc private func quitApp() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let otherInstances = NSRunningApplication.runningApplications(withBundleIdentifier: Bundle.main.bundleIdentifier ?? "local.wxy.CopyPath")
if otherInstances.contains(where: { $0.processIdentifier != ProcessInfo.processInfo.processIdentifier }) {
    exit(0)
}
app.setActivationPolicy(.accessory)
let delegate = AppDelegate()
app.delegate = delegate
app.run()
