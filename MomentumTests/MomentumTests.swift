import Testing
@testable import Momentum

@Test func taskPriorityOrdering() async throws {
    #expect(TaskPriority.high < TaskPriority.medium)
    #expect(TaskPriority.medium < TaskPriority.low)
}

@Test func taskPriorityLabels() async throws {
    #expect(TaskPriority.high.label == "High")
    #expect(TaskPriority.medium.label == "Medium")
    #expect(TaskPriority.low.label == "Low")
}

@Test func momentumTaskDefaults() async throws {
    let task = MomentumTask(title: "Test task")
    #expect(task.title == "Test task")
    #expect(task.priority == .medium)
    #expect(task.status == .todo)
    #expect(task.completedAt == nil)
}

@Test func taskStatusRawValues() async throws {
    #expect(TaskStatus.todo.rawValue == 0)
    #expect(TaskStatus.inProgress.rawValue == 1)
    #expect(TaskStatus.done.rawValue == 2)
}
