import SwiftUI

struct ChipView: View {
    let title: String
    let symbol: String
    let normalOpacity: Double
    let highlightedOpacity: Double
    let runningOpacity: Double

    var body: some View {
        ZStack {
            chipFace.opacity(normalOpacity)
            chipFace
                .scaleEffect(1.08)
                .opacity(highlightedOpacity)
            chipFace
                .overlay(ProgressView().controlSize(.small))
                .opacity(runningOpacity)
        }
        .animation(.spring(response: 0.18, dampingFraction: 0.7), value: highlightedOpacity)
        .frame(width: RingGeometry.chipSize, height: RingGeometry.chipSize)
    }

    private var chipFace: some View {
        VStack(spacing: 4) {
            Image(symbol)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
            Text(title)
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(DesignTokens.text)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DesignTokens.surfaceRaised)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(DesignTokens.line, lineWidth: 1)
        )
    }
}
