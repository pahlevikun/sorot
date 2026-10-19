import CoreGraphics

struct RingGeometry {
    static let orbitRadius: CGFloat = 132
    static let chipSize: CGFloat = 52
    static let deadZoneRadius: CGFloat = 56
    static let maxChips = 5
    static let fadeInDuration: TimeInterval = 0.09
    static let armedDelay: TimeInterval = 0.12
    static let undoWindow: TimeInterval = 3.0
    static let trackingInterval: TimeInterval = 1.0 / 60.0

    /// Halo is 26 pt wide and the buddy leans up to 2.4 pt, so a 26 pt gap from
    /// the pointer tip leaves visible air at every lean and screen edge.
    static let buddyInset: CGFloat = 26
    static let buddySize: CGFloat = 30

    /// Buddy centre for a pointer at `pointer` on a screen of `screenSize`.
    /// Four candidate corners are tried inward-first so the halo never covers
    /// the pointer and never leaves the screen. Returned point is the centre.
    static func buddyCentre(
        pointer: CGPoint,
        screenSize: CGSize,
        preferred: BuddyCorner = .bottomRight
    ) -> CGPoint {
        let half = buddySize / 2
        let gap = buddyInset + half
        let margin = half + 2

        let candidates: [CGPoint] = BuddyCorner.ordered(from: preferred).map { corner in
            switch corner {
            case .bottomRight: return CGPoint(x: pointer.x + gap, y: pointer.y + gap)
            case .bottomLeft: return CGPoint(x: pointer.x - gap, y: pointer.y + gap)
            case .topRight: return CGPoint(x: pointer.x + gap, y: pointer.y - gap)
            case .topLeft: return CGPoint(x: pointer.x - gap, y: pointer.y - gap)
            }
        }

        let fits = { (point: CGPoint) in
            point.x - margin >= 0 && point.x + margin <= screenSize.width
                && point.y - margin >= 0 && point.y + margin <= screenSize.height
        }

        if let fitting = candidates.first(where: fits) { return fitting }
        return candidates[0].clamped(within: screenSize, margin: margin)
    }

    enum BuddyCorner: CaseIterable {
        case bottomRight, bottomLeft, topRight, topLeft

        static func ordered(from preferred: BuddyCorner) -> [BuddyCorner] {
            var result = [preferred]
            result += allCases.filter { $0 != preferred }
            return result
        }
    }

    /// Chips grow out of the press point: interpolate from `center` to the final
    /// position. Pure, so the opening motion is testable without a display.
    static func bloomed(_ point: CGPoint, from center: CGPoint, bloom: CGFloat) -> CGPoint {
        CGPoint(
            x: center.x + (point.x - center.x) * bloom,
            y: center.y + (point.y - center.y) * bloom
        )
    }

    static func centres(count: Int, around center: CGPoint) -> [CGPoint] {
        let chipCount = max(1, min(count, maxChips))
        guard chipCount > 1 else {
            return [CGPoint(x: center.x, y: center.y - orbitRadius)]
        }
        let step = 360.0 / Double(chipCount)
        return (0 ..< chipCount).map { index in
            let degrees = -90.0 + step * Double(index)
            let radians = degrees * .pi / 180
            return CGPoint(
                x: center.x + orbitRadius * CGFloat(cos(radians)),
                y: center.y + orbitRadius * CGFloat(sin(radians))
            )
        }
    }

    static func hitTest(point: CGPoint, center: CGPoint, count: Int) -> Int? {
        let deltaX = point.x - center.x
        let deltaY = point.y - center.y
        let distance = (deltaX * deltaX + deltaY * deltaY).squareRoot()
        if distance < deadZoneRadius { return nil }

        let chips = centres(count: count, around: center)
        guard !chips.isEmpty else { return nil }
        if chips.count == 1 { return 0 }

        // Angular selection, so aiming far past a chip outward still commits to it.
        // The tolerance stops short of the midpoint between neighbours.
        let step = 360.0 / Double(min(count, maxChips))
        let tolerance = min(30.0, step / 2 - 1)
        let pointerAngle = atan2(deltaY, deltaX) * 180 / .pi

        var best: (index: Int, delta: Double)?
        for (index, chip) in chips.enumerated() {
            let chipAngle = atan2(chip.y - center.y, chip.x - center.x) * 180 / .pi
            var delta = abs(pointerAngle - chipAngle).truncatingRemainder(dividingBy: 360)
            if delta > 180 { delta = 360 - delta }
            if delta <= tolerance, delta < (best?.delta ?? .greatestFiniteMagnitude) {
                best = (index, delta)
            }
        }
        return best?.index
    }
}

extension CGPoint {
    func clamped(within size: CGSize, margin: CGFloat) -> CGPoint {
        CGPoint(
            x: min(max(x, margin), size.width - margin),
            y: min(max(y, margin), size.height - margin)
        )
    }
}
