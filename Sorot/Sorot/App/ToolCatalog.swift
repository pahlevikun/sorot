import Foundation

enum SorotTools {
    static func all() -> [any Tool] {
        [
            textTool(
                id: "uppercase", titleKey: "tool.uppercase.title", symbol: "tool.uppercase",
                contexts: [.selection], transform: { .text(TextTools.uppercase($0)) }
            ),
            textTool(
                id: "lowercase", titleKey: "tool.lowercase.title", symbol: "tool.lowercase",
                contexts: [.selection], transform: { .text(TextTools.lowercase($0)) }
            ),
            textTool(
                id: "titlecase", titleKey: "tool.titlecase.title", symbol: "tool.titlecase",
                contexts: [.selection], transform: { .text(TextTools.titleCase($0)) }
            ),
            textTool(
                id: "slug", titleKey: "tool.slug.title", symbol: "tool.slug",
                contexts: [.selection], transform: { .text(TextTools.slug($0)) }
            ),
            textTool(
                id: "copyplain", titleKey: "tool.copyplain.title", symbol: "tool.copyplain",
                contexts: [.selection, .none],
                transform: { .clipboard(TextTools.stripFormatting($0)) }
            ),
            textTool(
                id: "trimlines", titleKey: "tool.trimlines.title", symbol: "tool.trimlines",
                contexts: [.selection, .terminal], transform: { .text(TextTools.trimLines($0)) }
            ),
            textTool(
                id: "sortlines", titleKey: "tool.sortlines.title", symbol: "tool.sortlines",
                contexts: [.selection, .terminal], transform: { .text(TextTools.sortLines($0)) }
            ),
            textTool(
                id: "uniquelines", titleKey: "tool.uniquelines.title", symbol: "tool.uniquelines",
                contexts: [.selection, .terminal], transform: { .text(TextTools.uniqueLines($0)) }
            ),
            textTool(
                id: "base64", titleKey: "tool.base64.title", symbol: "tool.base64",
                contexts: [.selection, .none],
                transform: { input in
                    guard let value = DataTools.base64Auto(input) else { return nil }
                    return .clipboard(value)
                }
            ),
            textTool(
                id: "sha256", titleKey: "tool.sha256.title", symbol: "tool.sha256",
                contexts: [.selection, .none],
                transform: { .clipboard(DataTools.sha256($0)) }
            ),
            textTool(
                id: "md5", titleKey: "tool.md5.title", symbol: "tool.md5",
                contexts: [.selection, .none],
                transform: { .clipboard(DataTools.md5($0)) }
            ),
            textTool(
                id: "prettyjson", titleKey: "tool.prettyjson.title", symbol: "tool.prettyjson",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.prettyJSON(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "minifyjson", titleKey: "tool.minifyjson.title", symbol: "tool.minifyjson",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.minifyJSON(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "urlencode", titleKey: "tool.urlencode.title", symbol: "tool.urlencode",
                contexts: [.selection], transform: { .text(DataTools.urlEncode($0)) }
            ),
            textTool(
                id: "urldecode", titleKey: "tool.urldecode.title", symbol: "tool.urldecode",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.urlDecode(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "jwt", titleKey: "tool.jwt.title", symbol: "tool.jwt",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.decodeJWT(input) else { return nil }
                    return .preview(value)
                }
            ),
            textTool(
                id: "unit", titleKey: "tool.unit.title", symbol: "tool.unit",
                contexts: [.selection],
                transform: { input in
                    guard let value = UnitTools.convert(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "timestamp", titleKey: "tool.timestamp.title", symbol: "tool.timestamp",
                contexts: [.selection],
                transform: { input in
                    if let iso = DataTools.timestampToISO(input) { return .text(iso) }
                    if let stamp = DataTools.isoToTimestamp(input) { return .text(stamp) }
                    return nil
                }
            ),
            textTool(
                id: "tsv", titleKey: "tool.tsv.title", symbol: "tool.tsv",
                contexts: [.region],
                transform: { _ in nil }
            ),
            textTool(
                id: "csv", titleKey: "tool.csv.title", symbol: "tool.csv",
                contexts: [.region],
                transform: { _ in nil }
            ),
        ]
    }

    private static func textTool(
        id: String,
        titleKey: String,
        symbol: String,
        contexts: Set<ContextSnapshot.KindKey>,
        transform: @escaping (String) -> ToolResult?
    ) -> Tool {
        AnyTool(
            id: id,
            titleKey: titleKey,
            symbol: symbol,
            kind: .instant,
            contexts: contexts,
            availability: { context in
                guard contexts.contains(context.kind.key) else { return false }
                if case .selection(let hasText) = context.kind { return hasText }
                return true
            },
            transform: transform
        )
    }
}
