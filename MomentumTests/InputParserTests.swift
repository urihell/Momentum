import XCTest
@testable import Momentum

final class InputParserTests: XCTestCase {
    func testPlainText_defaultsMedium() {
        let result = InputParser.parse("Fix the deploy script")
        XCTAssertEqual(result.title, "Fix the deploy script")
        XCTAssertEqual(result.priority, .medium)
    }

    func testHighPrioritySuffix() {
        let result = InputParser.parse("Call back vendor !h")
        XCTAssertEqual(result.title, "Call back vendor")
        XCTAssertEqual(result.priority, .high)
    }

    func testLowPrioritySuffix() {
        let result = InputParser.parse("Update slides !l")
        XCTAssertEqual(result.title, "Update slides")
        XCTAssertEqual(result.priority, .low)
    }

    func testSuffixMustBeExact_noFalseMatch() {
        let result = InputParser.parse("Review PR !hotfix branch")
        XCTAssertEqual(result.title, "Review PR !hotfix branch")
        XCTAssertEqual(result.priority, .medium)
    }

    func testEmptyString() {
        let result = InputParser.parse("")
        XCTAssertEqual(result.title, "")
        XCTAssertEqual(result.priority, .medium)
    }

    func testWhitespaceHandling() {
        let result = InputParser.parse("  Do laundry !h  ")
        XCTAssertEqual(result.title, "Do laundry")
        XCTAssertEqual(result.priority, .high)
    }
}
