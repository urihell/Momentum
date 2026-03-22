import SwiftUI

struct TaskListView: View {
    let tasks: [MomentumTask]
    let onStart: (MomentumTask) -> Void
    let onComplete: (MomentumTask) -> Void
    let onDelete: (MomentumTask) -> Void

    var body: some View {
        List {
            ForEach(tasks) { task in
                TaskRowView(
                    task: task,
                    onStart: { onStart(task) },
                    onComplete: { onComplete(task) },
                    onDelete: { onDelete(task) }
                )
            }
        }
        .listStyle(.plain)
    }
}
