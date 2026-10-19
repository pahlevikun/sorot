import XCTest
@testable import Sorot

final class RingBloomTests: XCTestCase {
    let center = CGPoint(x: 500, y: 400)

    func test_atZeroBloomEveryChipSitsOnThePressPoint() {
        for chip in RingGeometry.centres(count: 5, around: center) {
            let start = RingGeometry.bloomed(chip, from: center, bloom: 0)
            XCTAssertEqual(start.x, center.x, accuracy: 0.001)
            XCTAssertEqual(start.y, center.y, accuracy: 0.001)
        }
    }

    func test_atFullBloomChipsReachTheirOrbit() {
        for chip in RingGeometry.centres(count: 5, around: center) {
            let placed = RingGeometry.bloomed(chip, from: center, bloom: 1)
            XCTAssertEqual(chip.x, placed.x, accuracy: 0.001)
            XCTAssertEqual(chip.y, placed.y, accuracy: 0.001)
        }
    }

    func test_halfBloomSitsHalfwayAlongTheRadius() {
        let chip = RingGeometry.centres(count: 4, around: center)[0]
        let mid = RingGeometry.bloomed(chip, from: center, bloom: 0.5)
        let deltaX = mid.x - center.x
        let deltaY = mid.y - center.y
        let distance = (deltaX * deltaX + deltaY * deltaY).squareRoot()
        XCTAssertEqual(Double(distance), Double(RingGeometry.orbitRadius) / 2, accuracy: 0.001)
    }

    func test_bloomNeverPushesAChipPastItsOrbit() {
        for step in 0...10 {
            let bloom = CGFloat(step) / 10
            for chip in RingGeometry.centres(count: 5, around: center) {
                let placed = RingGeometry.bloomed(chip, from: center, bloom: bloom)
                let deltaX = placed.x - center.x
                let deltaY = placed.y - center.y
                let distance = (deltaX * deltaX + deltaY * deltaY).squareRoot()
                XCTAssertLessThanOrEqual(Double(distance),
                                         Double(RingGeometry.orbitRadius) + 0.001)
            }
        }
    }
}
