import SwiftUI

/// The buddy. A small companion that trails the pointer, breathes while idle,
/// leans toward the chip the user is aiming at, and folds into a spinner while
/// a tool runs. Motion is hand-tuned springs, not a library.
struct BuddyView: View {
    let state: State

    enum State: Equatable {
        case idle
        case leaning(CGFloat)
        case running
    }

    @State private var breath: CGFloat = 0
    @State private var spin: Double = 0

    private var lean: CGFloat {
        if case let .leaning(angle) = state { return angle }
        return 0
    }

    private var isRunning: Bool { state == .running }

    var body: some View {
        ZStack {
            halo
                .opacity(isRunning ? 0.9 : 0.55)
            core
                .rotationEffect(.degrees(spin))
        }
        .frame(width: 30, height: 30)
        .scaleEffect(isRunning ? 0.86 : 1 + breath * 0.05)
        .rotationEffect(.degrees(Double(lean) * 0.12))
        .offset(x: lean * 0.9, y: lean * 0.35)
        .animation(.spring(response: 0.34, dampingFraction: 0.72), value: lean)
        .animation(.spring(response: 0.22, dampingFraction: 0.8), value: isRunning)
        .onAppear(perform: startBreathing)
        .onChange(of: isRunning) { _, running in
            if running { startSpinning() } else { spin = 0 }
        }
    }

    private var core: some View {
        ZStack {
            Circle()
                .fill(DesignTokens.accent)
                .frame(width: 11, height: 11)
            if isRunning {
                Circle()
                    .trim(from: 0, to: 0.34)
                    .stroke(DesignTokens.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    .frame(width: 20, height: 20)
            }
        }
    }

    private var halo: some View {
        Circle()
            .fill(DesignTokens.accent.opacity(0.14))
            .frame(width: 26, height: 26)
            .blur(radius: 4)
    }

    private func startBreathing() {
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            breath = 1
        }
    }

    private func startSpinning() {
        spin = 0
        withAnimation(.linear(duration: 0.7).repeatForever(autoreverses: false)) {
            spin = 360
        }
    }
}
