import Foundation
import SwiftData

@Model
final class MomentumTask: Identifiable {
    var id: UUID
    var title: String
    var priorityRaw: Int
    var statusRaw: Int
    var sortOrder: Int
    var createdAt: Date
    var completedAt: Date?

    var priority: TaskPriority {
        get { TaskPriority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var status: TaskStatus {
        get { TaskStatus(rawValue: statusRaw) ?? .todo }
        set { statusRaw = newValue.rawValue }
    }

    init(title: String, priority: TaskPriority = .medium, sortOrder: Int = Int.max) {
        self.id = UUID()
        self.title = title
        self.priorityRaw = priority.rawValue
        self.statusRaw = TaskStatus.todo.rawValue
        self.sortOrder = sortOrder
        self.createdAt = Date()
        self.completedAt = nil
    }
}
