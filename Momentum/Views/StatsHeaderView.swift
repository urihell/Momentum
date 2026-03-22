import SwiftUI

struct StatsHeaderView: View {
    let streak: Int
    let completedToday: Int
    let totalToday: Int

    var body: some View {
        HStack {
            if streak > 0 {
                Label("\(streak)-day streak", systemImage: "flame.fill")
                    .foregroundStyle(.orange)
            }
            Spacer()
            Text("\(completedToday)/\(totalToday) done today")
                .foregroundStyle(.secondary)
        }
        .font(.caption)
        .padding(.horizontal)
        .padding(.vertical, 6)
    }
}
