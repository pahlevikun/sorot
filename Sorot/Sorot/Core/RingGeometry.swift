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
