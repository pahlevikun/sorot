import Foundation

enum TextTools {
    static func uppercase(_ string: String) -> String {
        string.uppercased()
    }

    static func lowercase(_ string: String) -> String {
        string.lowercased()
    }

    static func titleCase(_ string: String) -> String {
        let smallWords: Set<String> = [
            "dan", "di", "ke", "dari", "untuk", "dengan", "pada", "atau", "yang", "the", "a", "an", "of", "in", "on", "for", "to", "and",
        ]
        let words = string.split(separator: " ", omittingEmptySubsequences: false)
        return words.enumerated().map { index, word in
            let lower = word.lowercased()
            if index > 0, smallWords.contains(String(lower)) {
                return String(lower)
            }
            return lower.prefix(1).uppercased() + lower.dropFirst()
        }.joined(separator: " ")
    }

    static func slug(_ string: String) -> String {
        let folded = string.folding(options: .diacriticInsensitive, locale: .current).lowercased()
        let allowed = folded.unicodeScalars.map { scalar -> String in
            if CharacterSet.alphanumerics.contains(scalar) { return String(scalar) }
            return "-"
        }.joined()
        let collapsed = allowed.replacingOccurrences(
            of: "-+",
            with: "-",
            options: .regularExpression
        )
        return collapsed.trimmingCharacters(in: CharacterSet(charactersIn: "-"))
    }

    static func trimLines(_ string: String) -> String {
        string
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    static func sortLines(_ string: String) -> String {
        string.split(separator: "\n", omittingEmptySubsequences: false).sorted {
            $0.lexicographically($1) { $0 < $1 }
        }.map(String.init).joined(separator: "\n")
    }

    static func uniqueLines(_ string: String) -> String {
        var seen = Set<String>()
        var lines: [String] = []
        for line in string.split(separator: "\n", omittingEmptySubsequences: false) {
            let value = String(line)
            if seen.insert(value).inserted {
                lines.append(value)
            }
        }
        return lines.joined(separator: "\n")
    }

    static func stripFormatting(_ string: String) -> String {
        var result = string
        let patterns = [
            #"\*\*(.+?)\*\*"#,
            #"__(.+?)__"#,
            #"`(.+?)`"#,
            #"~~(.+?)~~"#,
            #"!\[.*?\]\(.*?\)"#,
            #"\[(.+?)\]\(.*?\)"#,
            #"^#+\s*"#,
        ]
        for pattern in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.anchorsMatchLines]) {
                let range = NSRange(result.startIndex..., in: result)
                if pattern.contains("(.+?)") && !pattern.hasPrefix("!") && !pattern.hasPrefix("\\[") {
                    result = regex.stringByReplacingMatches(
                        in: result,
                        options: [],
                        range: range,
                        withTemplate: "$1"
                    )
                } else {
                    result = regex.stringByReplacingMatches(
                        in: result,
                        options: [],
                        range: range,
                        withTemplate: ""
                    )
                }
            }
        }
        return result
    }
}
