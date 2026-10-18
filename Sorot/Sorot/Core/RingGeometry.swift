import CoreGraphics

/// Layout and hit testing for the radial tool wheel.
struct RingGeometry {
    static let orbitRadius: CGFloat = 132
    static let chipSize: CGFloat = 52
    static let hitRadius: CGFloat = 48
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

        var best: (index: Int, distance: CGFloat)?
        for (index, chip) in centres(count: count, around: center).enumerated() {
            let offsetX = point.x - chip.x
            let offsetY = point.y - chip.y
            let chipDistance = (offsetX * offsetX + offsetY * offsetY).squareRoot()
            if chipDistance <= hitRadius,
               chipDistance < (best?.distance ?? .greatestFiniteMagnitude) {
                best = (index, chipDistance)
            }
        }
        return best?.index
    }
}
