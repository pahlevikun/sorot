import XCTest
@testable import Sorot

final class TextToolsTests: XCTestCase {
    func test_uppercase() {
        XCTAssertEqual(TextTools.uppercase("halo dunia"), "HALO DUNIA")
    }

    func test_titleCaseKeepsSmallWordsLower() {
        XCTAssertEqual(TextTools.titleCase("laporan mingguan tim ops"), "Laporan Mingguan Tim Ops")
    }

    func test_slugStripsAccentsAndSpaces() {
        XCTAssertEqual(TextTools.slug("Rapat Mingguan Tim Ops"), "rapat-mingguan-tim-ops")
    }

    func test_slugDropsPunctuation() {
        XCTAssertEqual(TextTools.slug("Halo, dunia!"), "halo-dunia")
    }

    func test_trimLinesRemovesBlankAndTrailingSpace() {
        XCTAssertEqual(TextTools.trimLines("  a  \n\n  b  \n"), "a\nb")
    }

    func test_sortLinesIsStableAndCaseSensitive() {
        XCTAssertEqual(TextTools.sortLines("b\nA\nc"), "A\nb\nc")
    }

    func test_uniqueLinesKeepsFirstOccurrence() {
        XCTAssertEqual(TextTools.uniqueLines("a\nb\na\nc"), "a\nb\nc")
    }

    func test_stripFormattingRemovesMarkdownMarks() {
        XCTAssertEqual(TextTools.stripFormatting("**tebal** dan `kode`"), "tebal dan kode")
    }

    func test_stripFormattingKeepsPlainText() {
        XCTAssertEqual(TextTools.stripFormatting("teks biasa"), "teks biasa")
    }
}
