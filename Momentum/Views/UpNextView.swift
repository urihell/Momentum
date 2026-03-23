import SwiftUI

struct UpNextView: View {
    let tasks: [MomentumTask]
    let onStart: (MomentumTask) -> Void
    let onComplete: (MomentumTask) -> Void
    let onDelete: (MomentumTask) -> Void
    let onSave: () -> Void

    var body: some View {
        if !tasks.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Up Next")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                ForEach(tasks) { task in
                    UpNextRow(task: task, onStart: onStart, onComplete: onComplete, onDelete: onDelete, onSave: onSave)
                }
            }
        }
    }
}

private struct UpNextRow: View {
    let task: MomentumTask
    let onStart: (MomentumTask) -> Void
    let onComplete: (MomentumTask) -> Void
    let onDelete: (MomentumTask) -> Void
    let onSave: () -> Void
    @State private var isEditing = false
    @State private var editedTitle = ""

    var body: some View {
        HStack {
            Circle()
                .fill(task.priority.color)
                .frame(width: 6, height: 6)

            if isEditing {
                TextField("Task", text: $editedTitle)
                    .font(.callout)
                    .textFieldStyle(.plain)
                    .onSubmit {
                        task.title = editedTitle
                        isEditing = false
                        onSave()
                    }
            } else {
                Text(task.title)
                    .font(.callout)
                    .lineLimit(1)
            }

            Spacer()
            Button("Start") { onStart(task) }
                .font(.caption)
                .buttonStyle(.plain)
                .foregroundStyle(.blue)
        }
        .padding(.horizontal)
        .padding(.vertical, 2)
        .contextMenu {
            Button("Start") { onStart(task) }
            Button("Complete") { onComplete(task) }
            Divider()
            Button("Edit") {
                editedTitle = task.title
                isEditing = true
            }
            Menu("Priority") {
                Button("High") { task.priority = .high; onSave() }
                Button("Medium") { task.priority = .medium; onSave() }
                Button("Low") { task.priority = .low; onSave() }
            }
            Divider()
            Button("Delete", role: .destructive) { onDelete(task) }
        }
    }
}
