import SwiftUI

struct UpNextView: View {
    let tasks: [MomentumTask]
    let onStart: (MomentumTask) -> Void

    var body: some View {
        if !tasks.isEmpty {
            VStack(alignment: .leading, spacing: 4) {
                Text("Up Next")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)

                ForEach(tasks) { task in
                    HStack {
                        Circle()
                            .fill(task.priority.color)
                            .frame(width: 6, height: 6)
                        Text(task.title)
                            .font(.callout)
                            .lineLimit(1)
                        Spacer()
                        Button("Start") { onStart(task) }
                            .font(.caption)
                            .buttonStyle(.plain)
                            .foregroundStyle(.blue)
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 2)
                }
            }
        }
    }
}
