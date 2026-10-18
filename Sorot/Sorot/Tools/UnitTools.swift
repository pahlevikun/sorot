import Foundation

enum UnitTools {
    enum Dimension {
        case length, mass, temperature, data, area, speed
    }

    private static let locale = Locale(identifier: "id_ID")

    static func convert(_ string: String) -> String? {
        let trimmed = string.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let pattern = #"^([\d.,]+)\s*([a-z°]+)$"#
        guard let regex = try? NSRegularExpression(pattern: pattern),
              let match = regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)),
              let numberRange = Range(match.range(at: 1), in: trimmed),
              let unitRange = Range(match.range(at: 2), in: trimmed)
        else { return nil }

        let numberText = String(trimmed[numberRange]).replacingOccurrences(of: ",", with: ".")
        guard let value = Double(numberText) else { return nil }
        let unit = String(trimmed[unitRange])

        switch unit {
        case "inch", "in":
            return format(value * 2.54, unit: "cm")
        case "cm":
            return format(value / 2.54, unit: "inch")
        case "km":
            return format(roundTo(2, value * 0.621371), unit: "mi")
        case "mi", "mile":
            return format(roundTo(2, value / 0.621371), unit: "km")
        case "c", "°c":
            return format(value * 9 / 5 + 32, unit: "°F", decimals: 0)
        case "f", "°f":
            return format((value - 32) * 5 / 9, unit: "°C", decimals: 1)
        case "kb":
            return format(value / 1024, unit: "MB", decimals: 0)
        case "mb":
            return format(value * 1024, unit: "KB", decimals: 0)
        default:
            return nil
        }
    }

    private static func roundTo(_ decimals: Int, _ value: Double) -> Double {
        let factor = pow(10.0, Double(decimals))
        return (value * factor).rounded() / factor
    }

    private static func format(_ value: Double, unit: String, decimals: Int = 2) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.minimumFractionDigits = decimals
        formatter.maximumFractionDigits = decimals
        formatter.numberStyle = .decimal
        let number = formatter.string(from: NSNumber(value: value)) ?? String(value)
        return "\(number) \(unit)"
    }
}
