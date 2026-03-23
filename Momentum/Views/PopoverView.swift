import SwiftUI
import SwiftData

struct PopoverView: View {
    let container: ModelContainer
    @State private var allTasks: [MomentumTask] = []
    @State private var isAddingTask = false
    @State private var newTaskTitle = ""
    @State private var showSettings = false
    @State private var showCompleted = false
    @FocusState private var isTextFieldFocused: Bool
    var nudgeManager: NudgeManager
    var focusEngine: FocusEngine

    private var modelContext: ModelContext {
        container.mainContext
    }

    private var activeTasks: [MomentumTask] {
        allTasks.filter { $0.status != .done }
    }

    private var todoTasks: [MomentumTask] {
        allTasks.filter { $0.status == .todo }
    }

    private var currentTask: MomentumTask? {
        allTasks.first { $0.status == .inProgress }
    }

    private var completedToday: [MomentumTask] {
        let startOfDay = Calendar.current.startOfDay(for: Date())
        return allTasks.filter { $0.status == .done && ($0.completedAt ?? .distantPast) >= startOfDay }
    }

    private var doneTasks: [MomentumTask] {
        allTasks.filter { $0.status == .done }.sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    private var nextSuggested: [MomentumTask] {
        Array(todoTasks.prefix(3))
    }

    var body: some View {
        VStack(spacing: 0) {
            if showSettings {
                // Settings view inline
                SettingsView(nudgeManager: nudgeManager, onDone: { showSettings = false })
            } else {
                // Header
                HStack {
                    StatsHeaderView(streak: 0, completedToday: completedToday.count, totalToday: activeTasks.count + completedToday.count)
                    Spacer()

                    Button {
                        isAddingTask.toggle()
                        if isAddingTask {
                            isTextFieldFocused = true
                        }
                    } label: {
                        Image(systemName: "plus")
                    }
                    .buttonStyle(.plain)

                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gear")
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 8)
                }
                .padding(.vertical, 6)

                // Add task field
                if isAddingTask {
                    HStack(spacing: 8) {
                        TextField("New task... (!h or !l for priority)", text: $newTaskTitle)
                            .textFieldStyle(.roundedBorder)
                            .focused($isTextFieldFocused)
                            .onSubmit { addTask() }
                        Button("Add") { addTask() }
                            .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 6)
                }

                Divider()

                // Content
                VStack(spacing: 0) {
                    if activeTasks.isEmpty && doneTasks.isEmpty {
                        EmptyStateView()
                    }

                    if let current = currentTask {
                        CurrentTaskCard(
                            task: current,
                            focusEngine: focusEngine,
                            onDone: { completeTask(current) }
                        )
                        .padding(.top, 8)
                        .padding(.bottom, 4)
                    }

                    if !todoTasks.isEmpty {
                        let top3Ids = Set(todoTasks.prefix(3).map(\.id))

                        List {
                            ForEach(Array(todoTasks.enumerated()), id: \.element.id) { index, task in
                                let isRecommended = top3Ids.contains(task.id)
                                TaskRowView(
                                    task: task,
                                    onStart: { startTask(task) },
                                    onComplete: { completeTask(task) },
                                    onDelete: { deleteTask(task) },
                                    onSave: { try? modelContext.save(); refreshTasks() },
                                    showStartButton: isRecommended
                                )
                                if index == 2 && todoTasks.count > 3 {
                                    Divider()
                                }
                            }
                            .onMove { source, destination in
                                moveTask(from: source, to: destination)
                            }
                        }
                        .listStyle(.plain)
                        .frame(minHeight: 60, maxHeight: 300)
                    }

                    // Completed section
                    if !doneTasks.isEmpty {
                        Divider().padding(.horizontal)

                        Button {
                            withAnimation { showCompleted.toggle() }
                        } label: {
                            HStack {
                                Text("Completed (\(doneTasks.count))")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Image(systemName: showCompleted ? "chevron.up" : "chevron.down")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 6)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)

                        if showCompleted {
                            ForEach(doneTasks) { task in
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.green)
                                        .font(.caption)
                                    Text(task.title)
                                        .font(.callout)
                                        .strikethrough()
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                    Spacer()
                                    if let date = task.completedAt {
                                        Text(date, style: .relative)
                                            .font(.caption2)
                                            .foregroundStyle(.tertiary)
                                    }
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 2)
                                .contextMenu {
                                    Button("Delete", role: .destructive) { deleteTask(task) }
                                }
                            }
                            .padding(.bottom, 4)
                        }
                    }
                }
            }
        }
        .frame(width: 320)
        .onAppear {
            refreshTasks()
        }
    }

    private func refreshTasks() {
        let descriptor = FetchDescriptor<MomentumTask>(
            sortBy: [
                SortDescriptor(\.sortOrder, order: .forward),
                SortDescriptor(\.createdAt, order: .forward)
            ]
        )
        allTasks = (try? modelContext.fetch(descriptor)) ?? []
    }

    private func addTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let parsed = InputParser.parse(trimmed)
        let maxOrder = allTasks.map(\.sortOrder).max() ?? -1
        let task = MomentumTask(title: parsed.title, priority: parsed.priority, sortOrder: maxOrder + 1)
        modelContext.insert(task)
        try? modelContext.save()
        newTaskTitle = ""
        isAddingTask = false
        refreshTasks()
    }

    private func startTask(_ task: MomentumTask) {
        if let current = currentTask, current.id != task.id {
            current.statusRaw = TaskStatus.todo.rawValue
        }
        task.statusRaw = TaskStatus.inProgress.rawValue
        try? modelContext.save()
        focusEngine.startSession(taskTitle: task.title)
        nudgeManager.cancelIdleNudge()
        refreshTasks()
    }

    private func completeTask(_ task: MomentumTask) {
        task.statusRaw = TaskStatus.done.rawValue
        task.completedAt = Date()
        try? modelContext.save()
        focusEngine.stop()
        nudgeManager.scheduleIdleNudge()
        SoundPlayer.playCompletion()
        refreshTasks()
    }

    private func moveTask(from source: IndexSet, to destination: Int) {
        var reordered = todoTasks
        reordered.move(fromOffsets: source, toOffset: destination)
        for (index, task) in reordered.enumerated() {
            task.sortOrder = index
        }
        try? modelContext.save()
        refreshTasks()
    }

    private func deleteTask(_ task: MomentumTask) {
        if task.status == .inProgress {
            focusEngine.stop()
            nudgeManager.scheduleIdleNudge()
        }
        modelContext.delete(task)
        try? modelContext.save()
        refreshTasks()
    }
}
