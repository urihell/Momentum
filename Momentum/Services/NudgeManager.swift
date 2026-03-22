import Foundation
import UserNotifications

@Observable
final class NudgeManager {
    var idleNudgeEnabled = true
    var checkInNudgeEnabled = true
    var endOfDayNudgeEnabled = true
    var endOfDayHour = 18 // 6 PM
    var idleThresholdMinutes = 15

    private var idleTimer: Timer?

    func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func scheduleIdleNudge() {
        guard idleNudgeEnabled else { return }
        idleTimer?.invalidate()
        idleTimer = Timer.scheduledTimer(withTimeInterval: TimeInterval(idleThresholdMinutes * 60),
                                          repeats: false) { [weak self] _ in
            self?.sendNotification(title: "Momentum",
                                   body: "Ready to pick your next task?")
        }
    }

    func cancelIdleNudge() {
        idleTimer?.invalidate()
        idleTimer = nil
    }

    func sendCheckIn(taskTitle: String) {
        guard checkInNudgeEnabled else { return }
        sendNotification(title: "Momentum", body: "Still on \(taskTitle)?")
    }

    func scheduleEndOfDay(streak: Int, completed: Int, remaining: Int) {
        guard endOfDayNudgeEnabled else { return }
        let content = UNMutableNotificationContent()
        content.title = "Momentum — Daily Summary"
        content.body = "\(completed) tasks done today. \(streak)-day streak. \(remaining) still open."
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.hour = endOfDayHour
        dateComponents.minute = 0

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "endOfDay", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
