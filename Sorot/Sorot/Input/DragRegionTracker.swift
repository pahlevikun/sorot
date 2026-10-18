import CoreGraphics
import Foundation

final class DragRegionTracker {
    var onRegion: ((CGRect) -> Void)?
    private var origin: CGPoint?

    func begin(at point: CGPoint) {
        origin = point
    }

    func update(to point: CGPoint) {
        guard let origin else { return }
        let rect = normalizedRect(from: origin, to: point)
        if rect.width >= 40, rect.height >= 40 {
            onRegion?(rect)
        }
    }

    func end() -> CGRect? {
        defer { origin = nil }
        guard let origin else { return nil }
        let rect = normalizedRect(from: origin, to: lastPoint ?? origin)
        guard rect.width >= 40, rect.height >= 40 else { return nil }
        return rect
    }

    private var lastPoint: CGPoint?

    func track(to point: CGPoint) {
        lastPoint = point
        update(to: point)
    }

    private func normalizedRect(from start: CGPoint, to end: CGPoint) -> CGRect {
        let originX = min(start.x, end.x)
        let originY = min(start.y, end.y)
        let width = abs(end.x - start.x)
        let height = abs(end.y - start.y)
        return CGRect(x: originX, y: originY, width: width, height: height)
    }
}
