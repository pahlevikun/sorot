import XCTest
@testable import Sorot

final class RingGeometryTests: XCTestCase {
    let center = CGPoint(x: 500, y: 400)

    func test_firstChipSitsAtTop() {
        let points = RingGeometry.centres(count: 4, around: center)
        XCTAssertEqual(points[0].x, 500, accuracy: 0.001)
        XCTAssertEqual(points[0].y, 400 - RingGeometry.orbitRadius, accuracy: 0.001)
    }

    func test_fourChipsAreEvenlySpacedClockwise() {
        let points = RingGeometry.centres(count: 4, around: center)
        XCTAssertEqual(points[1].x, 500 + RingGeometry.orbitRadius, accuracy: 0.001)
        XCTAssertEqual(points[2].y, 400 + RingGeometry.orbitRadius, accuracy: 0.001)
        XCTAssertEqual(points[3].x, 500 - RingGeometry.orbitRadius, accuracy: 0.001)
    }

    func test_deadZoneReturnsNil() {
        XCTAssertNil(RingGeometry.hitTest(point: CGPoint(x: 505, y: 404), center: center, count: 4))
    }

    func test_chipCentreHitsItsOwnChip() {
        for (index, chip) in RingGeometry.centres(count: 4, around: center).enumerated() {
            XCTAssertEqual(RingGeometry.hitTest(point: chip, center: center, count: 4), index)
        }
    }

    func test_overshootBeyondChipStillHits() {
        XCTAssertEqual(
            RingGeometry.hitTest(point: CGPoint(x: 500, y: 400 - 200), center: center, count: 4),
            0
        )
    }

    func test_gapBetweenChipsReturnsNil() {
        let radius = RingGeometry.orbitRadius
        let diagonal = CGPoint(x: 500 + radius * 0.707, y: 400 - radius * 0.707)
        XCTAssertNil(RingGeometry.hitTest(point: diagonal, center: center, count: 4))
    }

    func test_singleChipIsAtTop() {
        let points = RingGeometry.centres(count: 1, around: center)
        XCTAssertEqual(points[0].y, 400 - RingGeometry.orbitRadius, accuracy: 0.001)
    }

    func test_countIsClampedToMaxChips() {
        XCTAssertEqual(RingGeometry.centres(count: 9, around: center).count, RingGeometry.maxChips)
    }

    func test_zeroCountDoesNotCrash() {
        XCTAssertFalse(RingGeometry.centres(count: 0, around: center).isEmpty)
    }
}
