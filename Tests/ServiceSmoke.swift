import AppKit

@main
struct ServiceSmoke {
    enum Failure: Error { case clipboardSnapshot, serviceUnavailable, wrongResult, backgroundUI }

    static func run() throws {
        _ = NSApplication.shared
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("CopyPath-smoke-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("中文 空格 #%'文件.txt")
        let folder = directory.appendingPathComponent("文件夹", isDirectory: true)
        let link = directory.appendingPathComponent("文件链接")
        try Data().write(to: file)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: file)
        let urls = [file, folder, link]

        let general = NSPasteboard.general
        var saved: [NSPasteboardItem] = []
        for item in general.pasteboardItems ?? [] {
            let copy = NSPasteboardItem()
            for type in item.types {
                guard let data = item.data(forType: type) else { throw Failure.clipboardSnapshot }
                copy.setData(data, forType: type)
            }
            saved.append(copy)
        }
        let expected = urls.map(\.path).joined(separator: "\n")
        defer {
            // Restore only our output, so a concurrent user copy is never overwritten.
            if general.string(forType: .string) == expected {
                general.clearContents()
                if !saved.isEmpty { general.writeObjects(saved) }
            }
        }
        let input = NSPasteboard.withUniqueName()
        defer { input.releaseGlobally() }
        input.writeObjects(urls.map { $0 as NSURL })
        guard NSPerformService("复制绝对路径", input) else { throw Failure.serviceUnavailable }
        // A send-only service can return before it updates the general pasteboard.
        let deadline = Date().addingTimeInterval(3)
        while general.string(forType: .string) != expected, Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.02))
        }
        guard general.string(forType: .string) == expected else { throw Failure.wrongResult }
        let apps = NSRunningApplication.runningApplications(withBundleIdentifier: "local.wxy.CopyPath")
        guard apps.count == 1, apps[0].activationPolicy == .accessory else { throw Failure.backgroundUI }
        print("PASS: 已安装系统服务实际复制文件、文件夹及符号链接的绝对路径；单实例后台运行，无 Dock 图标；已恢复原剪贴板")
    }

    static func main() {
        do { try run() }
        catch {
            fputs("FAIL: 系统服务检查失败：\(error)\n", stderr)
            exit(1)
        }
    }
}
