import XCTest
@testable import Sorot

private struct FakeTool: Tool {
    let id: String
    let kind: ToolKind
    let contexts: Set<ContextSnapshot.KindKey>
    var title: String { id }
    var symbol: String { "circle" }
    func isAvailable(in context: ContextSnapshot) -> Bool {
        contexts.contains(context.kind.key)
    }

    func run(on input: String) -> ToolResult? { nil }
}

final class ToolRegistryTests: XCTestCase {
    let tools: [any Tool] = [
        FakeTool(id: "fix", kind: .ai, contexts: [.selection]),
        FakeTool(id: "copy", kind: .instant, contexts: [.selection]),
        FakeTool(id: "base64", kind: .instant, contexts: [.selection]),
        FakeTool(id: "tsv", kind: .instant, contexts: [.region]),
        FakeTool(id: "sort", kind: .instant, contexts: [.terminal]),
        FakeTool(id: "color", kind: .instant, contexts: [.none]),
    ]

    func test_selectionShowsOnlySelectionTools() {
        let registry = ToolRegistry(tools: tools)
        let ids = registry.tools(for: .init(kind: .selection(hasText: true), preview: "")).map(\.id)
        XCTAssertEqual(ids, ["copy", "base64", "fix"])
    }

    func test_emptySelectionFallsBackToNoneContext() {
        let registry = ToolRegistry(tools: tools)
        let ids = registry.tools(for: .init(kind: .selection(hasText: false), preview: "")).map(\.id)
        XCTAssertEqual(ids, ["color"])
    }

    func test_registryCapsAtMaxChips() {
        let many = (0 ..< 9).map { FakeTool(id: "t\($0)", kind: .instant, contexts: [.selection]) }
        let registry = ToolRegistry(tools: many)
        XCTAssertEqual(
            registry.tools(for: .init(kind: .selection(hasText: true), preview: "")).count,
            RingGeometry.maxChips
        )
    }

    func test_instantToolsComeBeforeAITools() {
        let registry = ToolRegistry(tools: [
            FakeTool(id: "a", kind: .ai, contexts: [.selection]),
            FakeTool(id: "b", kind: .instant, contexts: [.selection]),
        ])
        let ids = registry.tools(for: .init(kind: .selection(hasText: true), preview: "")).map(\.id)
        XCTAssertEqual(ids, ["b", "a"])
    }

    func test_unknownContextYieldsEmpty() {
        let registry = ToolRegistry(tools: tools)
        XCTAssertTrue(registry.tools(for: .init(kind: .image, preview: "")).isEmpty)
    }

    func test_previewIsTruncatedToEightyCharacters() {
        let long = String(repeating: "a", count: 200)
        XCTAssertEqual(
            ContextSnapshot(kind: .selection(hasText: true), preview: long).truncatedPreview.count,
            80
        )
    }
}
