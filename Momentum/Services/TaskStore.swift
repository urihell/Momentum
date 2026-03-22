import Foundation
import SwiftData

@Observable
final class TaskStore {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func addTask(title: String, priority: TaskPriority = .medium) -> MomentumTask {
        let task = MomentumTask(title: title, priority: priority)
        modelContext.insert(task)
        try? modelContext.save()
        return task
    }

    func deleteTask(_ task: MomentumTask) {
        modelContext.delete(task)
        try? modelContext.save()
    }

    func completeTask(_ task: MomentumTask) {
        task.status = .done
        task.completedAt = Date()
        try? modelContext.save()
    }

    func startTask(_ task: MomentumTask) {
        // Return any current in-progress task to todo
        if let current = currentTask(), current.id != task.id {
            current.status = .todo
        }
        task.status = .inProgress
        try? modelContext.save()
    }

    func currentTask() -> MomentumTask? {
        let descriptor = FetchDescriptor<MomentumTask>(
            predicate: #Predicate { $0.statusRaw == 1 }
        )
        return try? modelContext.fetch(descriptor).first
    }

    func nextSuggested(limit: Int = 3) -> [MomentumTask] {
        let descriptor = FetchDescriptor<MomentumTask>(
            predicate: #Predicate { $0.statusRaw == 0 },
            sortBy: [
                SortDescriptor(\.priorityRaw, order: .forward),
                SortDescriptor(\.createdAt, order: .forward)
            ]
        )
        let results = (try? modelContext.fetch(descriptor)) ?? []
        return Array(results.prefix(limit))
    }

    func allTodos() -> [MomentumTask] {
        let descriptor = FetchDescriptor<MomentumTask>(
            predicate: #Predicate { $0.statusRaw == 0 },
            sortBy: [
                SortDescriptor(\.priorityRaw, order: .forward),
                SortDescriptor(\.createdAt, order: .forward)
            ]
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func completedToday() -> [MomentumTask] {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        let descriptor = FetchDescriptor<MomentumTask>(
            predicate: #Predicate {
                $0.statusRaw == 2 && $0.completedAt != nil && $0.completedAt! >= startOfDay
            }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    func completedOn(date: Date) -> Int {
        let cal = Calendar.current
        let start = cal.startOfDay(for: date)
        let end = cal.date(byAdding: .day, value: 1, to: start)!
        let descriptor = FetchDescriptor<MomentumTask>(
            predicate: #Predicate {
                $0.statusRaw == 2 && $0.completedAt != nil && $0.completedAt! >= start && $0.completedAt! < end
            }
        )
        return (try? modelContext.fetch(descriptor))?.count ?? 0
    }
}
