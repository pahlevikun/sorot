import SwiftUI

enum DesignTokens {
    static let surface = Color(hex: 0x12151a)
    static let surfaceRaised = Color(hex: 0x20252c)
    static let line = Color(hex: 0x2a2f37)
    static let text = Color(hex: 0xe6e9ee)
    static let textMuted = Color(hex: 0x8b939f)
    static let textDim = Color(hex: 0x5d646f)

    /// The pointer's own palette. The buddy wears it so it reads as a second
    /// cursor rather than a coloured dot of its own.
    static let cursorFill = Color(hex: 0xffffff)
    static let cursorInk = Color(hex: 0x0b0d10)

    /// Brand colour. Only the app icon and the selected chip use it, so the
    /// overlay stays quiet while the app itself carries the identity.
    static let accent = Color(hex: 0x6bc9ba)
    static let accentSoft = Color(red: 107 / 255, green: 201 / 255, blue: 186 / 255, opacity: 0.16)
    static let success = Color(hex: 0x79c392)
    static let danger = Color(hex: 0xdb8c7c)
}

extension Color {
    init(hex: UInt32) {
        let red = Double((hex >> 16) & 0xff) / 255
        let green = Double((hex >> 8) & 0xff) / 255
        let blue = Double(hex & 0xff) / 255
        self.init(red: red, green: green, blue: blue)
    }
}
