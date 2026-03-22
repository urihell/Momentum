import SwiftUI

struct TaskRowView: View {
    let task: MomentumTask
    let onStart: () -> Void
    let onComplete: () -> Void
    let onDelete: () -> Void

    @State private var isEditing = false
    @State private var editedTitle: String = ""
    @State private var showDeleteConfirmation = false

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(task.priority.color)
                .frame(width: 8, height: 8)

            if isEditing {
                TextField("Task", text: $editedTitle)
                    .textFieldStyle(.plain)
                    .onSubmit {
                        task.title = editedTitle
                        isEditing = false
                    }
            } else {
                Text(task.title)
                    .lineLimit(1)
                    .onTapGesture(count: 2) {
                        editedTitle = task.title
                        isEditing = true
                    }
            }

            Spacer()
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .contextMenu {
            Button("Start") { onStart() }
            Button("Complete") { onComplete() }
            Divider()
            Menu("Priority") {
                Button("High") { task.priority = .high }
                Button("Medium") { task.priority = .medium }
                Button("Low") { task.priority = .low }
            }
            Divider()
            Button("Delete", role: .destructive) {
                if task.status == .inProgress {
                    showDeleteConfirmation = true
                } else {
                    onDelete()
                }
            }
        }
        .alert("Delete in-progress task?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("'\(task.title)' is currently in progress.")
        }
    }
}
