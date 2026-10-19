import XCTest
@testable import Sorot

final class RingCommitTests: XCTestCase {
    func test_collapseStartsAtFullBloom() {
        XCTAssertEqual(RingCommit.collapseBloom(from: 1, progress: 0), 1, accuracy: 0.001)
    }

    func test_collapseReachesZero() {
        XCTAssertEqual(RingCommit.collapseBloom(from: 1, progress: 1), 0, accuracy: 0.001)
    }

    func test_collapseHalvesAtHalfway() {
        XCTAssertEqual(RingCommit.collapseBloom(from: 1, progress: 0.5), 0.5, accuracy: 0.001)
    }

    func test_collapseNeverGoesNegative() {
        XCTAssertEqual(RingCommit.collapseBloom(from: 1, progress: 1.4), 0, accuracy: 0.001)
    }

    func test_chosenChipLiftsThenShrinks() {
        XCTAssertEqual(RingCommit.chosenScale(progress: 0), 1, accuracy: 0.001)
        XCTAssertEqual(RingCommit.chosenScale(progress: 0.45), RingCommit.chosenLift, accuracy: 0.001)
        XCTAssertEqual(RingCommit.chosenScale(progress: 1), 0, accuracy: 0.001)
    }

    func test_chosenChipNeverExceedsTheLiftCeiling() {
        for step in 0...20 {
            let scale = RingCommit.chosenScale(progress: Double(step) / 20)
            XCTAssertLessThanOrEqual(Double(scale), Double(RingCommit.chosenLift) + 0.001)
            XCTAssertGreaterThanOrEqual(Double(scale), -0.001)
        }
    }

    func test_otherChipsFadeBeforeTheWheelFinishesCollapsing() {
        XCTAssertEqual(RingCommit.othersOpacity(progress: 0), 1, accuracy: 0.001)
        XCTAssertEqual(RingCommit.othersOpacity(progress: 1), 0, accuracy: 0.001)
        XCTAssertLessThan(
            RingCommit.othersOpacity(progress: 0.5),
            RingCommit.othersOpacity(progress: 0.2)
        )
    }

    func test_dismissHappensAfterTheCollapseFinishes() {
        XCTAssertGreaterThan(RingCommit.dismissedDelay, RingCommit.collapseDuration)
    }
}
