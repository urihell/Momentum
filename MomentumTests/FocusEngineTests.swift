import XCTest
@testable import Momentum

final class FocusEngineTests: XCTestCase {
    func testSessionDuration_is25Minutes() {
        XCTAssertEqual(FocusEngine.sessionDuration, 25 * 60)
    }

    func testBreakDuration_is5Minutes() {
        XCTAssertEqual(FocusEngine.breakDuration, 5 * 60)
    }

    func testStartSession_setsRunningState() {
        let engine = FocusEngine()
        engine.startSession(taskTitle: "Test task")
        XCTAssertTrue(engine.isRunning)
        XCTAssertFalse(engine.isOnBreak)
        XCTAssertEqual(engine.currentTaskTitle, "Test task")
    }

    func testPauseAndResume() {
        let engine = FocusEngine()
        engine.startSession(taskTitle: "Test")
        engine.pause()
        XCTAssertFalse(engine.isRunning)
        engine.resume()
        XCTAssertTrue(engine.isRunning)
    }

    func testFormattedTimeRemaining() {
        let engine = FocusEngine()
        engine.secondsRemaining = 753 // 12:33
        XCTAssertEqual(engine.formattedTimeRemaining, "12:33")
    }
}
