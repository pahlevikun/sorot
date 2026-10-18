import Foundation

struct SelectionReader {
    static func snapshot(plainPress: Bool) -> ContextSnapshot {
        let bundleID = AccessibilityBridge.frontmostBundleID
        if let text = AccessibilityBridge.selectedText() {
            return ContextSnapshot(
                kind: .selection(hasText: true),
                preview: text,
                frontmostBundleID: bundleID
            )
        }
        if plainPress {
            return ContextSnapshot(kind: .none, preview: "", frontmostBundleID: bundleID)
        }
        return ContextSnapshot(kind: .selection(hasText: false), preview: "", frontmostBundleID: bundleID)
    }
}
