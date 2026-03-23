import SwiftUI

struct TaskRowView: View {
    let task: MomentumTask
    let onStart: () -> Void
    let onComplete: () -> Void
    let onDelete: () -> Void
    var onSave: (() -> Void)? = nil
    var showStartButton: Bool = false

    @State private var isEditing = false
    @State private var editedTitle: String = ""
    @State private var showDeleteConfirmation = false
    @State private var completionScale: CGFloat = 1.0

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
                        onSave?()
                    }
            } else {
                Text(task.title)
                    .lineLimit(1)
            }

            Spacer()

            if showStartButton {
                Button("Start") { onStart() }
                    .font(.caption)
                    .buttonStyle(.plain)
                    .foregroundStyle(.blue)
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .contextMenu {
            Button("Start") { onStart() }
            Button("Complete") { animateCompletion() }
            Divider()
            Button("Edit") {
                editedTitle = task.title
                isEditing = true
            }
            Menu("Priority") {
                Button("High") { task.priority = .high; onSave?() }
                Button("Medium") { task.priority = .medium; onSave?() }
                Button("Low") { task.priority = .low; onSave?() }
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
        .scaleEffect(completionScale)
        .alert("Delete in-progress task?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) { onDelete() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("'\(task.title)' is currently in progress.")
        }
    }

    private func animateCompletion() {
        withAnimation(.spring(response: 0.2, dampingFraction: 0.5)) {
            completionScale = 1.15
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeOut(duration: 0.15)) {
                completionScale = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                onComplete()
            }
        }
    }
}
