import Foundation

struct ContextSnapshot: Equatable {
    enum Kind: Equatable {
        case selection(hasText: Bool)
        case dragRegion
        case terminal
        case image
        case file
        case none
    }

    enum KindKey: Hashable {
        case selection
        case region
        case terminal
        case image
        case file
        case none
    }

    var kind: Kind
    var preview: String
    var frontmostBundleID: String?

    var truncatedPreview: String {
        String(preview.prefix(80))
    }
}

extension ContextSnapshot.Kind {
    var key: ContextSnapshot.KindKey {
        switch self {
        case .selection:
            return .selection
        case .dragRegion:
            return .region
        case .terminal:
            return .terminal
        case .image:
            return .image
        case .file:
            return .file
        case .none:
            return .none
        }
    }
}
