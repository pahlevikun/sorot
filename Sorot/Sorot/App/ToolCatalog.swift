import Foundation

enum SorotTools {
    static func all() -> [Tool] {
        [
            textTool(
                id: "uppercase", title: "HURUF BESAR", symbol: "tool.uppercase",
                contexts: [.selection], transform: { .text(TextTools.uppercase($0)) }
            ),
            textTool(
                id: "lowercase", title: "huruf kecil", symbol: "tool.lowercase",
                contexts: [.selection], transform: { .text(TextTools.lowercase($0)) }
            ),
            textTool(
                id: "titlecase", title: "Huruf Judul", symbol: "tool.titlecase",
                contexts: [.selection], transform: { .text(TextTools.titleCase($0)) }
            ),
            textTool(
                id: "slug", title: "Slug", symbol: "tool.slug",
                contexts: [.selection], transform: { .text(TextTools.slug($0)) }
            ),
            textTool(
                id: "copyplain", title: "Salin polos", symbol: "tool.copyplain",
                contexts: [.selection, .none],
                transform: { .clipboard(TextTools.stripFormatting($0)) }
            ),
            textTool(
                id: "trimlines", title: "Rapikan baris", symbol: "tool.trimlines",
                contexts: [.selection, .terminal], transform: { .text(TextTools.trimLines($0)) }
            ),
            textTool(
                id: "sortlines", title: "Urutkan baris", symbol: "tool.sortlines",
                contexts: [.selection, .terminal], transform: { .text(TextTools.sortLines($0)) }
            ),
            textTool(
                id: "uniquelines", title: "Hapus duplikat", symbol: "tool.uniquelines",
                contexts: [.selection, .terminal], transform: { .text(TextTools.uniqueLines($0)) }
            ),
            textTool(
                id: "base64", title: "Base64", symbol: "tool.base64",
                contexts: [.selection, .none],
                transform: { input in
                    guard let value = DataTools.base64Auto(input) else { return nil }
                    return .clipboard(value)
                }
            ),
            textTool(
                id: "sha256", title: "SHA256", symbol: "tool.sha256",
                contexts: [.selection, .none],
                transform: { .clipboard(DataTools.sha256($0)) }
            ),
            textTool(
                id: "md5", title: "MD5", symbol: "tool.md5",
                contexts: [.selection, .none],
                transform: { .clipboard(DataTools.md5($0)) }
            ),
            textTool(
                id: "prettyjson", title: "Rapi JSON", symbol: "tool.prettyjson",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.prettyJSON(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "minifyjson", title: "Rapat JSON", symbol: "tool.minifyjson",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.minifyJSON(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "urlencode", title: "Encode URL", symbol: "tool.urlencode",
                contexts: [.selection], transform: { .text(DataTools.urlEncode($0)) }
            ),
            textTool(
                id: "urldecode", title: "Decode URL", symbol: "tool.urldecode",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.urlDecode(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "jwt", title: "Baca JWT", symbol: "tool.jwt",
                contexts: [.selection],
                transform: { input in
                    guard let value = DataTools.decodeJWT(input) else { return nil }
                    return .preview(value)
                }
            ),
            textTool(
                id: "unit", title: "Ubah satuan", symbol: "tool.unit",
                contexts: [.selection],
                transform: { input in
                    guard let value = UnitTools.convert(input) else { return nil }
                    return .text(value)
                }
            ),
            textTool(
                id: "timestamp", title: "Ubah waktu", symbol: "tool.timestamp",
                contexts: [.selection],
                transform: { input in
                    if let iso = DataTools.timestampToISO(input) { return .text(iso) }
                    if let stamp = DataTools.isoToTimestamp(input) { return .text(stamp) }
                    return nil
                }
            ),
            textTool(
                id: "tsv", title: "Salin TSV", symbol: "tool.tsv",
                contexts: [.region],
                transform: { _ in nil }
            ),
            textTool(
                id: "csv", title: "Salin CSV", symbol: "tool.csv",
                contexts: [.region],
                transform: { _ in nil }
            ),
        ]
    }

    private static func textTool(
        id: String,
        title: String,
        symbol: String,
        contexts: Set<ContextSnapshot.KindKey>,
        transform: @escaping (String) -> ToolResult?
    ) -> Tool {
        AnyTool(
            id: id,
            title: title,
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
