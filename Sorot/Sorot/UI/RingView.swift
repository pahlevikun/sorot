import SwiftUI

struct RingView: View {
    let tools: [any Tool]
    let highlightedIndex: Int?
    let runningIndex: Int?
    let visible: Bool
    let center: CGPoint
    let pointer: CGPoint
    let screenSize: CGSize
    let marquee: CGRect?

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
                    .position(point)
                }
                BuddyView(state: buddyState)
                    .position(buddyPoint)
                    .opacity(visible ? 1 : 0)
                    .animation(.easeOut(duration: RingGeometry.fadeInDuration), value: visible)
            }
        }
        .frame(width: screenSize.width, height: screenSize.height)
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
        let offsetX: CGFloat = 35
        let offsetY: CGFloat = 25
        var point = CGPoint(x: pointer.x + offsetX, y: pointer.y + offsetY)
        if point.x + 40 > screenSize.width {
            point.x = pointer.x - offsetX
        }
        if point.y + 40 > screenSize.height {
            point.y = pointer.y - offsetY
        }
        return point
    }
}
