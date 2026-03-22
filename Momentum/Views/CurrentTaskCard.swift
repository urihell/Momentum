import SwiftUI

struct CurrentTaskCard: View {
    let task: MomentumTask
    let focusEngine: FocusEngine
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(task.priority.color)
                    .frame(width: 8, height: 8)
                Text(task.title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
            }

            Text(focusEngine.formattedTimeRemaining)
                .font(.system(.title, design: .monospaced))
                .foregroundStyle(focusEngine.isOnBreak ? .blue : .primary)

            HStack(spacing: 12) {
                if focusEngine.sessionCompleted {
                    Button("Mark Done") { onDone() }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                    Button("Keep Going") { focusEngine.startSession(taskTitle: task.title) }
                } else if focusEngine.isOnBreak {
                    Button("Skip Break") {
                        focusEngine.stop()
                        focusEngine.secondsRemaining = FocusEngine.sessionDuration
                    }
                } else if focusEngine.isRunning {
                    Button("Pause") { focusEngine.pause() }
                } else if focusEngine.currentTaskTitle != nil {
                    Button("Resume") { focusEngine.resume() }
                } else {
                    Button("Start") { focusEngine.startSession(taskTitle: task.title) }
                }

                if !focusEngine.sessionCompleted {
                    Button("Done") { onDone() }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                }
            }
        }
        .padding()
        .background(.quaternary.opacity(0.5))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(.horizontal)
    }
}
