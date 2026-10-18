import Foundation

enum RingPhase: Equatable {
    case idle
    case armed(armedAt: TimeInterval)
    case hovering(index: Int)
    case running(toolID: String)
    case done(toolID: String, undoUntil: TimeInterval)
    case failed(message: String)

    func afterUndoWindow(now: TimeInterval) -> RingPhase {
        switch self {
        case let .done(toolID, undoUntil) where now >= undoUntil:
            return .idle
        case .done:
            return self
        default:
            return self
        }
    }
}

struct RingMachine {
    static let armedDelay: TimeInterval = RingGeometry.armedDelay
    static let undoWindow: TimeInterval = RingGeometry.undoWindow

    var phase: RingPhase = .idle
    private var armedAt: TimeInterval?

    var highlightedIndex: Int? {
        if case let .hovering(index) = phase { return index }
        return nil
    }

    func isVisible(at now: TimeInterval) -> Bool {
        switch phase {
        case let .armed(started):
            return now - started >= Self.armedDelay
        case .hovering, .running:
            return true
        case let .done(_, undoUntil):
            return now < undoUntil
        case .failed:
            return true
        case .idle:
            return false
        }
    }

    mutating func modifierDown(now: TimeInterval) {
        armedAt = now
        phase = .armed(armedAt: now)
    }

    mutating func modifierUp(now: TimeInterval) {
        if case .hovering = phase,
           let armedAt,
           now - armedAt >= Self.armedDelay {
            phase = .running(toolID: "")
        } else {
            phase = .idle
        }
        self.armedAt = nil
    }

    mutating func pointerMoved(hit: Int?, now: TimeInterval) {
        guard let armedAt else { return }
        guard now - armedAt >= Self.armedDelay else { return }
        if let hit {
            phase = .hovering(index: hit)
        } else if case .hovering = phase {
            phase = .armed(armedAt: armedAt)
        }
    }

    mutating func started(toolID: String) {
        phase = .running(toolID: toolID)
    }

    mutating func finished(toolID: String, now: TimeInterval) {
        phase = .done(toolID: toolID, undoUntil: now + Self.undoWindow)
        armedAt = nil
    }

    mutating func cancelled() {
        phase = .idle
        armedAt = nil
    }

    mutating func failed(_ message: String) {
        phase = .failed(message: message)
        armedAt = nil
    }
}
