import SwiftUI

struct BuddyView: View {
    let highlighted: Bool
    let phaseOpacity: Double

    @State private var breathe = false

    var body: some View {
        ZStack {
            buddyShape
                .opacity(phaseOpacity * (highlighted ? 0.0 : 1.0))
                .scaleEffect(breathe ? 1.04 : 0.96)
            buddyShape
                .opacity(phaseOpacity * (highlighted ? 1.0 : 0.0))
                .scaleEffect(1.08)
                .rotationEffect(.degrees(highlighted ? 8 : 0))
        }
        .animation(.spring(response: 0.18, dampingFraction: 0.7), value: highlighted)
        .onAppear {
            withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }

    private var buddyShape: some View {
        RoundedRectangle(cornerRadius: 6, style: .continuous)
            .fill(DesignTokens.accent)
            .frame(width: 14, height: 18)
            .shadow(color: DesignTokens.accent.opacity(0.35), radius: 4, y: 2)
    }
}
