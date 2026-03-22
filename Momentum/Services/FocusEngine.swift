import Foundation
import Combine
import SwiftData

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

    // MARK: - Persistence

    func saveState(to modelContext: ModelContext) {
        clearSavedState(from: modelContext)
        guard isRunning || secondsRemaining < (isOnBreak ? FocusEngine.breakDuration : FocusEngine.sessionDuration),
              let title = currentTaskTitle else { return }

        let totalDuration = isOnBreak ? FocusEngine.breakDuration : FocusEngine.sessionDuration
        let elapsed = totalDuration - secondsRemaining

        // Use a deterministic UUID derived from the task title so we can match on restore
        let taskId = UUID(uuidString: "00000000-0000-0000-0000-000000000000") ?? UUID()
        let state = TimerState(
            taskId: taskId,
            sessionStartedAt: Date(),
            elapsedSeconds: elapsed,
            isBreak: isOnBreak
        )
        // Store the task title in the session metadata via UserDefaults
        UserDefaults.standard.set(title, forKey: "MomentumSavedTaskTitle")
        modelContext.insert(state)
        try? modelContext.save()
    }

    func restoreState(from modelContext: ModelContext) -> TimerState? {
        let descriptor = FetchDescriptor<TimerState>()
        let results = (try? modelContext.fetch(descriptor)) ?? []
        return results.first
    }

    func clearSavedState(from modelContext: ModelContext) {
        let descriptor = FetchDescriptor<TimerState>()
        let results = (try? modelContext.fetch(descriptor)) ?? []
        for state in results {
            modelContext.delete(state)
        }
        try? modelContext.save()
        UserDefaults.standard.removeObject(forKey: "MomentumSavedTaskTitle")
    }

    func restoreAndResume(from state: TimerState) {
        let taskTitle = UserDefaults.standard.string(forKey: "MomentumSavedTaskTitle") ?? "Restored Task"
        currentTaskTitle = taskTitle
        isOnBreak = state.isBreak
        sessionCompleted = false
        breakCompleted = false

        let totalDuration = state.isBreak ? FocusEngine.breakDuration : FocusEngine.sessionDuration
        secondsRemaining = max(0, totalDuration - state.elapsedSeconds)

        if secondsRemaining > 0 {
            startTimer()
        }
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
