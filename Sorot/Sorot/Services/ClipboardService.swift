import AppKit

enum ClipboardService {
    static func write(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    static func read() -> String? {
        NSPasteboard.general.string(forType: .string)
    }
}
