import SwiftUI

/// The buddy. A small companion drawn in the pointer's own colours so it reads
/// as a second cursor, not a separate ornament. It trails the pointer, leans
/// toward the aimed chip, and pulses while a tool runs.
struct BuddyView: View {
    let state: State

    enum State: Equatable {
        case idle
        case leaning(CGFloat)
        case running
    }

    @State private var breath: CGFloat = 0
    @State private var pulse = false

    private var lean: CGFloat {
        if case let .leaning(angle) = state { return angle }
        return 0
    }

    private var isRunning: Bool { state == .running }

    var body: some View {
        ZStack {
            RippleRing(active: isRunning, delay: 0)
            RippleRing(active: isRunning, delay: 0.5)
            halo
                .opacity(isRunning ? (pulse ? 0.50 : 0.20) : 0.28)
            core
                .scaleEffect(isRunning ? (pulse ? 1.18 : 1.0) : 1 + breath * 0.05)
        }
        .frame(width: 30, height: 30)
        .rotationEffect(.degrees(Double(lean) * 4))
        .offset(x: lean * 2.4, y: lean * 0.9)
        .animation(.spring(response: 0.34, dampingFraction: 0.72), value: lean)
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                breath = 1
            }
        }
        .onChange(of: isRunning) { _, running in
            pulse = false
            guard running else { return }
            withAnimation(.easeInOut(duration: 0.62).repeatForever(autoreverses: true)) {
                pulse = true
            }
        }
    }

    /// A white disc inside a dark ring: the same two-tone as the arrow.
    private var core: some View {
        Circle()
            .fill(DesignTokens.cursorFill)
            .frame(width: 10, height: 10)
            .overlay(
                Circle().stroke(DesignTokens.cursorInk, lineWidth: 1.4)
            )
            .shadow(color: DesignTokens.cursorInk.opacity(0.5), radius: 1.5, y: 0.5)
    }

    private var halo: some View {
        Circle()
            .fill(DesignTokens.cursorFill)
            .frame(width: 26, height: 26)
            .blur(radius: 5)
    }
}

/// One ring that grows out of the buddy and fades as it reaches the edge.
private struct RippleRing: View {
    let active: Bool
    let delay: Double

    @State private var expanded = false

    var body: some View {
        Circle()
            .stroke(DesignTokens.cursorInk.opacity(0.72), lineWidth: 2)
            .frame(width: 20, height: 20)
            .scaleEffect(expanded ? 1.65 : 0.55)
            .opacity(active && expanded ? 0 : (active ? 0.7 : 0))
            .onChange(of: active) { _, running in
                expanded = false
                guard running else { return }
                withAnimation(.easeOut(duration: 1.0).repeatForever(autoreverses: false)
                    .delay(delay)) {
                    expanded = true
                }
            }
    }
}
