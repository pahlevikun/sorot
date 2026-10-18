import XCTest
@testable import Sorot

final class UnitToolsTests: XCTestCase {
    func test_inchToCentimetre() {
        XCTAssertEqual(UnitTools.convert("12 inch"), "30,48 cm")
    }

    func test_kilometreToMile() {
        XCTAssertEqual(UnitTools.convert("2,5 km"), "1,55 mi")
    }

    func test_celsiusToFahrenheit() {
        XCTAssertEqual(UnitTools.convert("30 c"), "86 °F")
    }

    func test_kilobyteToMegabyte() {
        XCTAssertEqual(UnitTools.convert("2048 kb"), "2 MB")
    }

    func test_proseReturnsNil() {
        XCTAssertNil(UnitTools.convert("rapat jam 10"))
    }

    func test_unknownUnitReturnsNil() {
        XCTAssertNil(UnitTools.convert("12 banana"))
    }
}
