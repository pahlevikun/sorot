import XCTest
@testable import Sorot

final class DataToolsTests: XCTestCase {
    func test_base64EncodesPlainText() {
        XCTAssertEqual(DataTools.base64Auto("halo"), "aGFsbw==")
    }

    func test_base64DecodesValidInput() {
        XCTAssertEqual(DataTools.base64Auto("aGFsbw=="), "halo")
    }

    func test_base64EncodesGarbageInsteadOfFailing() {
        XCTAssertEqual(DataTools.base64Auto("!!!nope!!!"), "ISEhbm9wZSEhIQ==")
    }

    func test_sha256KnownVector() {
        XCTAssertEqual(
            DataTools.sha256("abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        )
    }

    func test_md5KnownVector() {
        XCTAssertEqual(DataTools.md5("abc"), "900150983cd24fb0d6963f7d28e17f72")
    }

    func test_prettyJSONReformatsSorted() {
        XCTAssertEqual(
            DataTools.prettyJSON("{\"b\":2,\"a\":1}"),
            "{\n  \"a\" : 1,\n  \"b\" : 2\n}"
        )
    }

    func test_prettyJSONRejectsPlainText() {
        XCTAssertNil(DataTools.prettyJSON("halo"))
    }

    func test_minifyJSON() {
        XCTAssertEqual(DataTools.minifyJSON("{\n  \"a\" : 1\n}"), "{\"a\":1}")
    }

    func test_urlRoundTrip() {
        let encoded = DataTools.urlEncode("a b&c")
        XCTAssertEqual(DataTools.urlDecode(encoded), "a b&c")
    }

    func test_jwtPayloadDecoded() {
        let token = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.sig"
        XCTAssertTrue(DataTools.decodeJWT(token)?.contains("\"sub\"") == true)
    }

    func test_jwtRejectsTwoSegments() {
        XCTAssertNil(DataTools.decodeJWT("a.b"))
    }

    func test_timestampToISO() {
        XCTAssertEqual(DataTools.timestampToISO("1700000000"), "2023-11-14T22:13:20Z")
    }

    func test_isoToTimestamp() {
        XCTAssertEqual(DataTools.isoToTimestamp("2023-11-14T22:13:20Z"), "1700000000")
    }
}
