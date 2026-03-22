import SwiftUI
import SwiftData

struct PopoverView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MomentumTask> { $0.statusRaw != 2 },
           sort: [SortDescriptor(\MomentumTask.priorityRaw),
                  SortDescriptor(\MomentumTask.createdAt)])
    private var activeTasks: [MomentumTask]

    @State private var taskStore: TaskStore?
    @State private var focusEngine = FocusEngine()
    @State private var isAddingTask = false
    @State private var newTaskTitle = ""
    @State private var showSettings = false
    @State private var showRecoveryAlert = false
    @State private var recoveredState: TimerState?
    var nudgeManager: NudgeManager

    private var currentTask: MomentumTask? {
        taskStore?.currentTask()
    }

    private var nextSuggested: [MomentumTask] {
        taskStore?.nextSuggested() ?? []
    }

    private var allTodos: [MomentumTask] {
        taskStore?.allTodos() ?? []
    }

    private var completedTodayCount: Int {
        taskStore?.completedToday().count ?? 0
    }

    private var currentStreak: Int {
        guard let store = taskStore else { return 0 }
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        var completionsByDay: [Date: Int] = [:]
        for offset in 0..<30 {
            guard let day = cal.date(byAdding: .day, value: -offset, to: today) else { continue }
            completionsByDay[day] = store.completedOn(date: day)
        }
        return StreakTracker.calculateStreak(completionsByDay: completionsByDay)
    }

    private var weeklyData: [(date: Date, count: Int)] {
        guard let store = taskStore else { return [] }
        return StreakTracker.weeklyCompletions(using: store.completedOn)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                StatsHeaderView(
                    streak: currentStreak,
                    completedToday: completedTodayCount,
                    totalToday: activeTasks.count + completedTodayCount
                )
                Spacer()
                Button {
                    isAddingTask.toggle()
                } label: {
                    Image(systemName: "plus")
                        .font(.caption)
                }
                .buttonStyle(.plain)

                Button {
                    showSettings.toggle()
                } label: {
                    Image(systemName: "gear")
                        .font(.caption)
                }
                .buttonStyle(.plain)
                .padding(.trailing)
            }

            if isAddingTask {
                HStack(spacing: 8) {
                    TextField("New task...", text: $newTaskTitle)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            addTask()
                        }
                    Button("Add") {
                        addTask()
                    }
                    .disabled(newTaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(.horizontal)
                .padding(.vertical, 6)
            }

            Divider()

            if activeTasks.isEmpty {
                EmptyStateView()
            } else {
                ScrollView {
                    VStack(spacing: 8) {
                        if let current = currentTask {
                            CurrentTaskCard(
                                task: current,
                                focusEngine: focusEngine,
                                onDone: { completeTask(current) }
                            )
                            .padding(.top, 8)
                        }

                        UpNextView(tasks: nextSuggested) { task in
                            startTask(task)
                        }

                        if !allTodos.isEmpty {
                            Divider()
                                .padding(.horizontal)
                        }
                    }

                    TaskListView(
                        tasks: allTodos,
                        onStart: { startTask($0) },
                        onComplete: { completeTask($0) },
                        onDelete: { deleteTask($0) }
                    )
                    .frame(minHeight: CGFloat(allTodos.count) * 36)
                }
            }

            if !weeklyData.isEmpty {
                Divider()
                WeeklyChartView(data: weeklyData)
            }
        }
        .frame(width: 320)
        .frame(minHeight: 200)
        .sheet(isPresented: $showSettings) {
            SettingsView(nudgeManager: nudgeManager)
        }
        .alert("Resume Session?", isPresented: $showRecoveryAlert) {
            Button("Resume") {
                if let state = recoveredState {
                    focusEngine.restoreAndResume(from: state)
                    focusEngine.clearSavedState(from: modelContext)
                    recoveredState = nil
                }
            }
            Button("Discard", role: .cancel) {
                focusEngine.clearSavedState(from: modelContext)
                recoveredState = nil
            }
        } message: {
            if let state = recoveredState {
                let totalDuration = state.isBreak ? FocusEngine.breakDuration : FocusEngine.sessionDuration
                let remaining = max(0, totalDuration - state.elapsedSeconds)
                let minutes = remaining / 60
                let taskTitle = UserDefaults.standard.string(forKey: "MomentumSavedTaskTitle") ?? "a task"
                Text("You had \(minutes) minutes left on \(taskTitle). Resume?")
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.willTerminateNotification)) { _ in
            focusEngine.saveState(to: modelContext)
        }
        .onAppear {
            if taskStore == nil {
                taskStore = TaskStore(modelContext: modelContext)
            }
            // Check for persisted timer state on launch
            if let state = focusEngine.restoreState(from: modelContext) {
                recoveredState = state
                showRecoveryAlert = true
            }
        }
    }

    private func addTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        _ = taskStore?.addTask(title: trimmed)
        newTaskTitle = ""
        isAddingTask = false
    }

    private func startTask(_ task: MomentumTask) {
        taskStore?.startTask(task)
        focusEngine.startSession(taskTitle: task.title)
        nudgeManager.cancelIdleNudge()
    }

    private func completeTask(_ task: MomentumTask) {
        taskStore?.completeTask(task)
        focusEngine.stop()
        nudgeManager.scheduleIdleNudge()
        SoundPlayer.playCompletion()
    }

    private func deleteTask(_ task: MomentumTask) {
        if task.status == .inProgress {
            focusEngine.stop()
            nudgeManager.scheduleIdleNudge()
        }
        taskStore?.deleteTask(task)
    }
}
