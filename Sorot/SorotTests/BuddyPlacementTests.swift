import XCTest
@testable import Sorot

final class BuddyPlacementTests: XCTestCase {
    let screen = CGSize(width: 1440, height: 900)
    let halfOfBuddy = RingGeometry.buddySize / 2

    func test_prefersBottomRightForAPointerInTheMiddle() {
        let pointer = CGPoint(x: 700, y: 450)
        let centre = RingGeometry.buddyCentre(pointer: pointer, screenSize: screen)
        XCTAssertGreaterThan(centre.x, pointer.x)
        XCTAssertGreaterThan(centre.y, pointer.y)
    }

    func test_haloNeverTouchesThePointer() {
        for x in stride(from: 60.0, through: 1380.0, by: 60.0) {
            for y in stride(from: 60.0, through: 840.0, by: 60.0) {
                let pointer = CGPoint(x: x, y: y)
                let centre = RingGeometry.buddyCentre(pointer: pointer, screenSize: screen)
                let deltaX = centre.x - pointer.x
                let deltaY = centre.y - pointer.y
                let distance = (deltaX * deltaX + deltaY * deltaY).squareRoot()
                XCTAssertGreaterThanOrEqual(
                    distance, RingGeometry.buddyInset,
                    "buddy overlaps the pointer at \(x),\(y)"
                )
            }
        }
    }

    func test_buddyStaysOnScreenNearTheRightEdge() {
        let pointer = CGPoint(x: 1430, y: 450)
        let centre = RingGeometry.buddyCentre(pointer: pointer, screenSize: screen)
        XCTAssertLessThanOrEqual(centre.x + halfOfBuddy, screen.width)
        XCTAssertGreaterThanOrEqual(centre.x - halfOfBuddy, 0)
    }

    func test_buddyStaysOnScreenInTheBottomRightCorner() {
        let pointer = CGPoint(x: 1435, y: 895)
        let centre = RingGeometry.buddyCentre(pointer: pointer, screenSize: screen)
        XCTAssertLessThanOrEqual(centre.x + halfOfBuddy, screen.width)
        XCTAssertLessThanOrEqual(centre.y + halfOfBuddy, screen.height)
    }

    func test_buddyStaysOnScreenInTheTopLeftCorner() {
        let pointer = CGPoint(x: 2, y: 2)
        let centre = RingGeometry.buddyCentre(pointer: pointer, screenSize: screen)
        XCTAssertGreaterThanOrEqual(centre.x - halfOfBuddy, 0)
        XCTAssertGreaterThanOrEqual(centre.y - halfOfBuddy, 0)
    }

    func test_flipsSideWhenThePreferredCornerIsOffScreen() {
        let pointer = CGPoint(x: 1420, y: 450)
        let centre = RingGeometry.buddyCentre(pointer: pointer, screenSize: screen)
        XCTAssertLessThan(centre.x, pointer.x, "should have flipped to the left of the pointer")
    }

    func test_cornerOrderKeepsThePreferredFirst() {
        let order = RingGeometry.BuddyCorner.ordered(from: .topLeft)
        XCTAssertEqual(order.first, .topLeft)
        XCTAssertEqual(order.count, RingGeometry.BuddyCorner.allCases.count)
    }
}
