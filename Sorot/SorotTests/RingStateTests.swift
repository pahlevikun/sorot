import XCTest
@testable import Sorot

final class RingStateTests: XCTestCase {
    func test_startsIdle() {
        XCTAssertEqual(RingMachine().phase, .idle)
    }

    func test_modifierDownArmsButIsNotVisibleYet() {
        var machine = RingMachine()
        machine.modifierDown(now: 10)
        XCTAssertEqual(machine.phase, .armed(armedAt: 10))
        XCTAssertFalse(machine.isVisible(at: 10.05))
        XCTAssertTrue(machine.isVisible(at: 10.2))
    }

    func test_isVisibleArmedDelayBoundary() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        XCTAssertFalse(machine.isVisible(at: RingMachine.armedDelay - 0.001))
        XCTAssertTrue(machine.isVisible(at: RingMachine.armedDelay))
    }

    func test_pointerMoveArmedDelayBoundary() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 1, now: RingMachine.armedDelay - 0.001)
        XCTAssertNil(machine.highlightedIndex)
        machine.pointerMoved(hit: 1, now: RingMachine.armedDelay)
        XCTAssertEqual(machine.highlightedIndex, 1)
    }

    func test_pointerMoveBeforeArmedDelayIsIgnored() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 2, now: 0.05)
        XCTAssertNil(machine.highlightedIndex)
    }

    func test_pointerMoveHighlightsWhenVisible() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 2, now: 0.3)
        XCTAssertEqual(machine.highlightedIndex, 2)
        XCTAssertEqual(machine.phase, .hovering(index: 2))
    }

    func test_releaseWithoutHighlightCancels() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.modifierUp(now: 0.5)
        XCTAssertEqual(machine.phase, .idle)
    }

    func test_releaseInsideArmedDelayCancels() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 1, now: 0.05)
        machine.modifierUp(now: 0.09)
        XCTAssertEqual(machine.phase, .idle)
    }

    func test_releaseOnHighlightRuns() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 1, now: 0.3)
        machine.modifierUp(now: 0.5)
        XCTAssertEqual(machine.phase, .running(toolID: ""))
    }

    func test_finishOpensUndoWindowThenIdles() {
        var machine = RingMachine()
        machine.started(toolID: "t")
        machine.finished(toolID: "t", now: 20)
        XCTAssertEqual(machine.phase, .done(toolID: "t", undoUntil: 23))
        XCTAssertEqual(machine.phase.afterUndoWindow(now: 22.9), .done(toolID: "t", undoUntil: 23))
        XCTAssertEqual(machine.phase.afterUndoWindow(now: 23.5), .idle)
    }

    func test_failureClearsHighlight() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 1, now: 0.3)
        machine.failed("gagal")
        XCTAssertEqual(machine.phase, .failed(message: "gagal"))
        XCTAssertNil(machine.highlightedIndex)
    }

    func test_cancelledClearsEverything() {
        var machine = RingMachine()
        machine.modifierDown(now: 0)
        machine.pointerMoved(hit: 3, now: 0.3)
        machine.cancelled()
        XCTAssertEqual(machine.phase, .idle)
        XCTAssertNil(machine.highlightedIndex)
    }
}
