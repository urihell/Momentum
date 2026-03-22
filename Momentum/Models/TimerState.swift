import Foundation
import SwiftData

@Model
final class TimerState {
    var taskId: UUID
    var sessionStartedAt: Date
    var elapsedSeconds: Int
    var isBreak: Bool

    init(taskId: UUID, sessionStartedAt: Date, elapsedSeconds: Int = 0, isBreak: Bool = false) {
        self.taskId = taskId
        self.sessionStartedAt = sessionStartedAt
        self.elapsedSeconds = elapsedSeconds
        self.isBreak = isBreak
    }
}
