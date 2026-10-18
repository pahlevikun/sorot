import Foundation

struct ToolRegistry {
    let tools: [any Tool]

    init(tools: [any Tool]) {
        self.tools = tools
    }

    func tools(for context: ContextSnapshot) -> [any Tool] {
        let effective = effectiveContext(context)
        let available = tools.filter { $0.isAvailable(in: effective) }
        let sorted = available.sorted { lhs, rhs in
            if lhs.kind == rhs.kind { return lhs.id < rhs.id }
            return lhs.kind == .instant && rhs.kind == .ai
        }
        return Array(sorted.prefix(RingGeometry.maxChips))
    }

    private func effectiveContext(_ context: ContextSnapshot) -> ContextSnapshot {
        if case .selection(false) = context.kind {
            return ContextSnapshot(
                kind: .none,
                preview: context.preview,
                frontmostBundleID: context.frontmostBundleID
            )
        }
        return context
    }
}
