import XCTest
@testable import Sorot

final class TableShapeTests: XCTestCase {
    private func cell(_ text: String, x: CGFloat, y: CGFloat) -> TextObservation {
        TextObservation(text: text, box: CGRect(x: x, y: y, width: 0.1, height: 0.03))
    }

    func test_twoRowsTwoColumns() {
        let observations = [
            cell("Area", x: 0.05, y: 0.90), cell("Target", x: 0.40, y: 0.90),
            cell("Jakarta", x: 0.05, y: 0.80), cell("1240", x: 0.40, y: 0.80),
        ]
        XCTAssertEqual(
            TableShape.table(from: observations),
            [["Area", "Target"], ["Jakarta", "1240"]]
        )
    }

    func test_rowsAreOrderedTopToBottom() {
        let observations = [
            cell("bawah", x: 0.1, y: 0.20), cell("atas", x: 0.1, y: 0.80),
        ]
        XCTAssertEqual(TableShape.table(from: observations), [["atas"], ["bawah"]])
    }

    func test_columnsAreOrderedLeftToRight() {
        let observations = [
            cell("kanan", x: 0.70, y: 0.50), cell("kiri", x: 0.10, y: 0.50),
        ]
        XCTAssertEqual(TableShape.table(from: observations), [["kiri", "kanan"]])
    }

    func test_missingCellLeavesEmptyString() {
        let observations = [
            cell("A", x: 0.05, y: 0.90), cell("B", x: 0.55, y: 0.90),
            cell("1", x: 0.05, y: 0.80),
        ]
        XCTAssertEqual(
            TableShape.table(from: observations),
            [["A", "B"], ["1", ""]]
        )
    }

    func test_tsvJoinsWithTabsAndNewlines() {
        XCTAssertEqual(TableShape.tsv([["a", "b"], ["1", "2"]]), "a\tb\n1\t2")
    }

    func test_csvQuotesCellsWithSeparators() {
        XCTAssertEqual(TableShape.csv([["a,b", "c"]]), "\"a,b\",c")
    }

    func test_emptyInputYieldsNoRows() {
        XCTAssertEqual(TableShape.table(from: []), [])
    }
}
