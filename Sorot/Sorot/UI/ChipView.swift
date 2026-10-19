import SwiftUI

struct ChipView: View {
    let title: String
    let symbol: String
    let normalOpacity: Double
    let highlightedOpacity: Double
    let runningOpacity: Double

    var body: some View {
        ZStack {
            chipFace(style: .normal).opacity(normalOpacity)
            chipFace(style: .highlighted)
                .scaleEffect(1.06)
                .opacity(highlightedOpacity)
            chipFace(style: .running).opacity(runningOpacity)
        }
        .animation(.spring(response: 0.18, dampingFraction: 0.7), value: highlightedOpacity)
        .frame(width: RingGeometry.chipSize, height: RingGeometry.chipSize)
    }

    private enum Style {
        case normal, highlighted, running
    }

    private func chipFace(style: Style) -> some View {
        let isActive = style != .normal
        return VStack(spacing: 4) {
            Image(symbol)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .foregroundStyle(isActive ? DesignTokens.accent : DesignTokens.textMuted)
            Text(title)
                .font(.system(size: 9, weight: isActive ? .semibold : .medium))
                .foregroundStyle(isActive ? DesignTokens.text : DesignTokens.textMuted)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(isActive ? DesignTokens.surfaceRaised : DesignTokens.surface)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(isActive ? DesignTokens.accent : DesignTokens.line,
                        lineWidth: isActive ? 1.4 : 1)
        )
        .shadow(color: DesignTokens.cursorInk.opacity(isActive ? 0.45 : 0.25),
                radius: isActive ? 8 : 4, y: 2)
    }
}
