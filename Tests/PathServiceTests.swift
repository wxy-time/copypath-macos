import AppKit

@main
struct PathServiceTests {
    static func main() {
        let input = NSPasteboard.withUniqueName()
        let output = NSPasteboard.withUniqueName()
        defer { input.releaseGlobally(); output.releaseGlobally() }
        let service = PathService(output: output)
        var error: NSString?

        let paths = ["/tmp/中文 空格 '引号' #%.txt", "/tmp/文件夹", "/"]
        input.writeObjects(paths.map { NSURL(fileURLWithPath: $0) })
        service.copyAbsolutePath(input, userData: nil, error: &error)
        precondition(error == nil)
        precondition(output.string(forType: .string) == paths.joined(separator: "\n"), "文件、多选、中文和特殊字符应保留原始路径")

        input.clearContents()
        input.setPropertyList(["/tmp/legacy file", "/Volumes/移动硬盘/目录"], forType: .init("NSFilenamesPboardType"))
        service.copyAbsolutePath(input, userData: nil, error: &error)
        precondition(error == nil)
        precondition(output.string(forType: .string) == "/tmp/legacy file\n/Volumes/移动硬盘/目录")

        for invalid in ["empty", "text", "web", "relative", "remote"] {
            input.clearContents()
            switch invalid {
            case "text": input.setString("/tmp/not-a-file-selection", forType: .string)
            case "web": input.writeObjects([NSURL(string: "https://example.com/file")!])
            case "relative": input.setPropertyList(["relative.txt"], forType: .init("NSFilenamesPboardType"))
            case "remote": input.writeObjects([NSURL(string: "file://other-host/tmp/file")!])
            default: break
            }
            output.clearContents()
            output.setString("保留已有剪贴板", forType: .string)
            error = nil
            service.copyAbsolutePath(input, userData: nil, error: &error)
            precondition(error != nil, "无效输入必须返回错误：\(invalid)")
            precondition(output.string(forType: .string) == "保留已有剪贴板", "无效输入不能清空剪贴板")
        }
        print("PASS: 文件、文件夹、多选、中文、空格、特殊字符、根目录、旧协议，以及无效输入保护")
    }
}
