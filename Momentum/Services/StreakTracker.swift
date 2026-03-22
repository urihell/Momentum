import Foundation

enum StreakTracker {
    static func calculateStreak(completionsByDay: [Date: Int]) -> Int {
        let cal = Calendar.current
        var day = cal.startOfDay(for: Date())
        var streak = 0

        while true {
            let count = completionsByDay[day] ?? 0
            if count > 0 {
                streak += 1
                guard let previousDay = cal.date(byAdding: .day, value: -1, to: day) else { break }
                day = previousDay
            } else {
                break
            }
        }

        return streak
    }

    static func weeklyCompletions(using fetchCount: (Date) -> Int) -> [(date: Date, count: Int)] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return (0..<7).reversed().map { offset in
            let date = cal.date(byAdding: .day, value: -offset, to: today)!
            return (date: date, count: fetchCount(date))
        }
    }
}
