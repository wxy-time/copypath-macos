import AppKit

final class PathService: NSObject {
    private let output: NSPasteboard

    init(output: NSPasteboard = .general) {
        self.output = output
    }

    static func paths(from pasteboard: NSPasteboard) -> [String] {
        let options: [NSPasteboard.ReadingOptionKey: Any] = [.urlReadingFileURLsOnly: true]
        if let urls = pasteboard.readObjects(forClasses: [NSURL.self], options: options) as? [URL],
           !urls.isEmpty {
            guard urls.allSatisfy({ $0.isFileURL && ($0.host == nil || $0.host == "" || $0.host == "localhost") }) else {
                return []
            }
            return urls.map(\.path)
        }
        // Older service clients still send the original filenames pasteboard type.
        let legacy = NSPasteboard.PasteboardType("NSFilenamesPboardType")
        guard let paths = pasteboard.propertyList(forType: legacy) as? [String],
              !paths.isEmpty, paths.allSatisfy({ $0.hasPrefix("/") }) else {
            return []
        }
        return paths
    }

    @objc func copyAbsolutePath(_ pasteboard: NSPasteboard,
                                userData: String?,
                                error: AutoreleasingUnsafeMutablePointer<NSString?>) {
        let paths = Self.paths(from: pasteboard)
        guard !paths.isEmpty else {
            error.pointee = "请选择文件或文件夹。"
            return
        }
        output.clearContents()
        if !output.setString(paths.joined(separator: "\n"), forType: .string) {
            error.pointee = "无法写入剪贴板，请重试。"
        }
    }
}
