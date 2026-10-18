import Foundation

enum ToolKind: Equatable {
    case instant
    case ai
}

enum ToolResult: Equatable {
    case text(String)
    case clipboard(String)
    case preview(String)
}

protocol Tool: Identifiable {
    var id: String { get }
    var title: String { get }
    var symbol: String { get }
    var kind: ToolKind { get }
    var contexts: Set<ContextSnapshot.KindKey> { get }
    func isAvailable(in context: ContextSnapshot) -> Bool
    func run(on input: String) -> ToolResult?
}

struct AnyTool: Tool {
    let id: String
    let titleKey: String
    var title: String { String(localized: String.LocalizationValue(titleKey)) }
    let symbol: String
    let kind: ToolKind
    let contexts: Set<ContextSnapshot.KindKey>
    let availability: (ContextSnapshot) -> Bool
    let transform: (String) -> ToolResult?

    func isAvailable(in context: ContextSnapshot) -> Bool {
        availability(context)
    }

    func run(on input: String) -> ToolResult? {
        transform(input)
    }
}
