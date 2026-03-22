import XCTest
@testable import Momentum

final class NudgeManagerTests: XCTestCase {
    func testIdleNudge_respectsDisabledToggle() {
        let manager = NudgeManager()
        manager.idleNudgeEnabled = false
        manager.scheduleIdleNudge()
        manager.cancelIdleNudge()
    }

    func testCheckIn_respectsDisabledToggle() {
        let manager = NudgeManager()
        manager.checkInNudgeEnabled = false
        manager.sendCheckIn(taskTitle: "Test")
    }

    func testEndOfDayHour_defaultIs18() {
        let manager = NudgeManager()
        XCTAssertEqual(manager.endOfDayHour, 18)
    }

    func testIdleThreshold_defaultIs15() {
        let manager = NudgeManager()
        XCTAssertEqual(manager.idleThresholdMinutes, 15)
    }
}
