import XCTest
import SwiftData
@testable import Momentum

@MainActor
final class TaskStoreTests: XCTestCase {
    private var container: ModelContainer!
    private var store: TaskStore!

    override func setUp() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer(for: MomentumTask.self, TimerState.self, configurations: config)
        store = TaskStore(modelContext: container.mainContext)
    }

    func testAddTask_createsWithDefaults() {
        let task = store.addTask(title: "Test task")
        XCTAssertEqual(task.title, "Test task")
        XCTAssertEqual(task.priority, .medium)
        XCTAssertEqual(task.status, .todo)
    }

    func testStartTask_setsInProgress() {
        let task = store.addTask(title: "Task")
        store.startTask(task)
        XCTAssertEqual(task.status, .inProgress)
    }

    func testStartTask_returnsCurrentToTodo() {
        let first = store.addTask(title: "First")
        let second = store.addTask(title: "Second")
        store.startTask(first)
        store.startTask(second)
        XCTAssertEqual(first.status, .todo)
        XCTAssertEqual(second.status, .inProgress)
    }

    func testCompleteTask_setsDoneAndTimestamp() {
        let task = store.addTask(title: "Task")
        store.completeTask(task)
        XCTAssertEqual(task.status, .done)
        XCTAssertNotNil(task.completedAt)
    }

    func testNextSuggested_orderedByPriorityThenAge() {
        let low = store.addTask(title: "Low", priority: .low)
        let high = store.addTask(title: "High", priority: .high)
        let medium = store.addTask(title: "Med", priority: .medium)
        let next = store.nextSuggested(limit: 3)
        XCTAssertEqual(next.map(\.title), ["High", "Med", "Low"])
    }
}
