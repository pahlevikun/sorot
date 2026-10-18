import AppKit
import Foundation

final class CursorTracker {
    private var timer: Timer?
    private var lastPoint: CGPoint?

    func start(_ onMove: @escaping (CGPoint) -> Void) {
        stop()
        timer = Timer.scheduledTimer(withTimeInterval: RingGeometry.trackingInterval, repeats: true) { _ in
            let point = NSEvent.mouseLocation
            if self.lastPoint != point {
                self.lastPoint = point
                onMove(point)
            }
        }
    }

    func stop() {
        timer?.invalidate()
        timer = nil
        lastPoint = nil
    }
}

enum ScreenCoordinates {
    static func viewPoint(_ screenPoint: CGPoint, in screen: NSScreen) -> CGPoint {
        CGPoint(
            x: screenPoint.x - screen.frame.minX,
            y: screen.frame.maxY - screenPoint.y
        )
    }

    static func screen(for point: CGPoint) -> NSScreen? {
        NSScreen.screens.first { $0.frame.contains(point) }
    }
}
