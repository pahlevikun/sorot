import Foundation

/// Closing motion for a chosen chip: the wheel contracts toward the pointer and
/// the chosen chip comes forward, so the click reads as a commit rather than a
/// menu that vanishes.
enum RingCommit {
    static let collapseDuration: TimeInterval = 0.22
    static let chosenLift: CGFloat = 1.32
    static let chosenDuration: TimeInterval = 0.12
    static let dismissedDelay: TimeInterval = 0.26

    /// Bloom value for the rest of the wheel while the chosen chip is leaving.
    static func collapseBloom(from bloom: CGFloat, progress: CGFloat) -> CGFloat {
        bloom * (1 - min(max(progress, 0), 1))
    }

    /// Scale of the chosen chip. It lifts first, then shrinks to nothing.
    static func chosenScale(progress: CGFloat) -> CGFloat {
        let t = min(max(progress, 0), 1)
        if t < 0.45 {
            return 1 + (chosenLift - 1) * (t / 0.45)
        }
        return chosenLift * (1 - (t - 0.45) / 0.55)
    }

    /// Opacity of everything except the chosen chip.
    static func othersOpacity(progress: CGFloat) -> Double {
        1 - Double(min(max(progress * 1.6, 0), 1))
    }
}
