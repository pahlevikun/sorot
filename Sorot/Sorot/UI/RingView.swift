import SwiftUI

struct RingView: View {
    let tools: [any Tool]
    let highlightedIndex: Int?
    let runningIndex: Int?
    let chosenIndex: Int?
    let visible: Bool
    let center: CGPoint
    let pointer: CGPoint
    let screenSize: CGSize
    let marquee: CGRect?

    @State private var bloom: CGFloat = 0
    @State private var commit: CGFloat = 0

    private var isCommitting: Bool { chosenIndex != nil }

    var body: some View {
        ZStack {
            if let marquee {
                MarqueeView(rect: marquee, screenSize: screenSize)
            }
            ZStack {
                ForEach(Array(tools.enumerated()), id: \.offset) { index, tool in
                    let point = chipPoint(index: index)
                    ChipView(
                        title: tool.title,
                        symbol: tool.symbol,
                        normalOpacity: opacity(for: index, state: .normal),
                        highlightedOpacity: opacity(for: index, state: .highlighted),
                        runningOpacity: opacity(for: index, state: .running)
                    )
                    .scaleEffect(chipScale(index: index))
                    .position(bloomed(point))
                    .opacity(chipOpacity(index: index))
                }
                BuddyView(state: buddyState)
                    .position(bloomed(buddyPoint))
                    .opacity(visible && !isCommitting ? 1 : 0)
                    .animation(.easeOut(duration: RingGeometry.fadeInDuration), value: visible)
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
        .onChange(of: visible) { _, shown in
            bloom = shown ? 0 : 1
            commit = 0
            guard shown else { return }
            withAnimation(.spring(response: 0.30, dampingFraction: 0.74)) { bloom = 1 }
        }
        .onChange(of: chosenIndex) { _, chosen in
            commit = 0
            guard chosen != nil else { return }
            withAnimation(.easeInOut(duration: RingCommit.collapseDuration)) { commit = 1 }
        }
    }

    private func bloomed(_ point: CGPoint) -> CGPoint {
        let effective = isCommitting
            ? RingCommit.collapseBloom(from: bloom, progress: commit)
            : bloom
        return RingGeometry.bloomed(point, from: center, bloom: effective)
    }

    /// The chosen chip lifts and then shrinks to nothing while the rest of the
    /// wheel contracts toward the pointer.
    private func chipScale(index: Int) -> CGFloat {
        let base = isCommitting ? RingCommit.collapseBloom(from: bloom, progress: commit) : bloom
        guard index == chosenIndex else { return base }
        return base * RingCommit.chosenScale(progress: commit)
    }

    private func chipOpacity(index: Int) -> Double {
        guard isCommitting, index != chosenIndex else { return 1 }
        return RingCommit.othersOpacity(progress: commit)
    }

    private enum ChipVisualState {
        case normal, highlighted, running
    }

    private func opacity(for index: Int, state: ChipVisualState) -> Double {
        let isHighlighted = highlightedIndex == index
        let isRunning = runningIndex == index
        switch state {
        case .normal:
            return visible && !isHighlighted && !isRunning ? 1 : 0
        case .highlighted:
            return visible && isHighlighted && !isRunning ? 1 : 0
        case .running:
            return visible && isRunning ? 1 : 0
        }
    }

    private func chipPoint(index: Int) -> CGPoint {
        let points = RingGeometry.centres(count: tools.count, around: center)
        return points[index]
    }

    private var buddyState: BuddyView.State {
        if runningIndex != nil { return .running }
        guard let highlightedIndex, highlightedIndex < tools.count else { return .idle }
        let chip = chipPoint(index: highlightedIndex)
        return .leaning(max(-1, min(1, (chip.x - center.x) / RingGeometry.orbitRadius)))
    }

    private var buddyPoint: CGPoint {
        RingGeometry.buddyCentre(pointer: pointer, screenSize: screenSize)
    }
}
