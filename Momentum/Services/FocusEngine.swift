import Foundation
import Combine

@Observable
final class FocusEngine {
    static let sessionDuration = 25 * 60
    static let breakDuration = 5 * 60

    var secondsRemaining: Int = FocusEngine.sessionDuration
    var isRunning = false
    var isOnBreak = false
    var currentTaskTitle: String?
    var sessionCompleted = false
    var breakCompleted = false

    private var timer: DispatchSourceTimer?

    var formattedTimeRemaining: String {
        let minutes = secondsRemaining / 60
        let seconds = secondsRemaining % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    func startSession(taskTitle: String) {
        currentTaskTitle = taskTitle
        secondsRemaining = FocusEngine.sessionDuration
        isOnBreak = false
        sessionCompleted = false
        breakCompleted = false
        startTimer()
    }

    func startBreak() {
        secondsRemaining = FocusEngine.breakDuration
        isOnBreak = true
        breakCompleted = false
        startTimer()
    }

    func pause() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }

    func resume() {
        startTimer()
    }

    func stop() {
        pause()
        secondsRemaining = FocusEngine.sessionDuration
        currentTaskTitle = nil
        isOnBreak = false
        sessionCompleted = false
        breakCompleted = false
    }

    private func startTimer() {
        timer?.cancel()
        isRunning = true
        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(deadline: .now() + 1, repeating: 1)
        source.setEventHandler { [weak self] in
            guard let self else { return }
            if self.secondsRemaining > 0 {
                self.secondsRemaining -= 1
            } else {
                self.pause()
                if self.isOnBreak {
                    self.breakCompleted = true
                } else {
                    self.sessionCompleted = true
                }
            }
        }
        source.resume()
        timer = source
    }
}
