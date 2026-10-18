import CryptoKit
import Foundation

enum DataTools {
    static func base64Auto(_ string: String) -> String? {
        // Decode first so a pasted token turns back into text. A short word
        // that happens to be valid base64 stays a word.
        if looksLikeBase64(string), !looksLikePlainWord(string), let decoded = decodeBase64(string) {
            return decoded
        }
        return string.data(using: .utf8)?.base64EncodedString()
    }

    private static func looksLikePlainWord(_ string: String) -> Bool {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count % 4 == 0, !trimmed.contains("=") else { return false }
        return trimmed.unicodeScalars.allSatisfy { CharacterSet.letters.contains($0) }
            && trimmed.count <= 8
    }

    static func sha256(_ string: String) -> String {
        let digest = SHA256.hash(data: Data(string.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func md5(_ string: String) -> String {
        let digest = Insecure.MD5.hash(data: Data(string.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func prettyJSON(_ string: String) -> String? {
        guard let data = string.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let pretty = try? JSONSerialization.data(
                  withJSONObject: object,
                  options: [.prettyPrinted, .sortedKeys]
              ),
              let text = String(data: pretty, encoding: .utf8)
        else { return nil }
        return text
    }

    static func minifyJSON(_ string: String) -> String? {
        guard let data = string.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data),
              let minified = try? JSONSerialization.data(withJSONObject: object, options: []),
              let text = String(data: minified, encoding: .utf8)
        else { return nil }
        return text
    }

    static func urlEncode(_ string: String) -> String {
        string.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? string
    }

    static func urlDecode(_ string: String) -> String? {
        string.removingPercentEncoding
    }

    static func decodeJWT(_ string: String) -> String? {
        let parts = string.split(separator: ".")
        guard parts.count >= 3 else { return nil }
        let payload = String(parts[1])
        guard let data = decodeBase64Data(padBase64(payload)),
              let text = String(data: data, encoding: .utf8)
        else { return nil }
        return text
    }

    static func timestampToISO(_ string: String) -> String? {
        guard let value = Double(string.trimmingCharacters(in: .whitespaces)) else { return nil }
        let date = Date(timeIntervalSince1970: value)
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: date)
    }

    static func isoToTimestamp(_ string: String) -> String? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        guard let date = formatter.date(from: string) else { return nil }
        return String(Int(date.timeIntervalSince1970))
    }

    private static func looksLikeBase64(_ string: String) -> Bool {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count % 4 == 0 else { return false }
        let allowed = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/=")
        return trimmed.unicodeScalars.allSatisfy { allowed.contains($0) }
    }

    private static func decodeBase64(_ string: String) -> String? {
        guard let data = decodeBase64Data(string),
              let text = String(data: data, encoding: .utf8)
        else { return nil }
        let printable = text.unicodeScalars.allSatisfy { scalar in
            !CharacterSet.controlCharacters.contains(scalar) || scalar == "\n" || scalar == "\t"
        }
        return printable ? text : nil
    }

    private static func decodeBase64Data(_ string: String) -> Data? {
        Data(base64Encoded: string)
    }

    private static func padBase64(_ string: String) -> String {
        let remainder = string.count % 4
        if remainder == 0 { return string }
        return string + String(repeating: "=", count: 4 - remainder)
    }
}
