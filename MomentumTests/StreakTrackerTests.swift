import XCTest
@testable import Momentum

final class StreakTrackerTests: XCTestCase {
    func testCalculateStreak_consecutiveDays() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let completionCounts: [Date: Int] = [
            today: 2,
            cal.date(byAdding: .day, value: -1, to: today)!: 1,
            cal.date(byAdding: .day, value: -2, to: today)!: 3
        ]
        let streak = StreakTracker.calculateStreak(completionsByDay: completionCounts)
        XCTAssertEqual(streak, 3)
    }

    func testCalculateStreak_brokenYesterday() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let completionCounts: [Date: Int] = [
            today: 1
        ]
        let streak = StreakTracker.calculateStreak(completionsByDay: completionCounts)
        XCTAssertEqual(streak, 1)
    }

    func testCalculateStreak_nothingToday() {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let completionCounts: [Date: Int] = [
            cal.date(byAdding: .day, value: -1, to: today)!: 2
        ]
        let streak = StreakTracker.calculateStreak(completionsByDay: completionCounts)
        XCTAssertEqual(streak, 0)
    }
}
