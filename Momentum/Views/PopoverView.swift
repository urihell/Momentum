import SwiftUI
import SwiftData

struct PopoverView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<MomentumTask> { $0.statusRaw != 2 },
           sort: [SortDescriptor(\MomentumTask.priorityRaw),
                  SortDescriptor(\MomentumTask.createdAt)])
    private var activeTasks: [MomentumTask]

    var body: some View {
        VStack(spacing: 0) {
            StatsHeaderView(streak: 0, completedToday: 0, totalToday: activeTasks.count)

            Divider()

            if activeTasks.isEmpty {
                EmptyStateView()
            } else {
                Text("Tasks go here")
                    .padding()
            }
        }
        .frame(width: 320)
        .frame(minHeight: 200)
    }
}
