import SwiftUI

struct WeeklyChartView: View {
    let data: [(date: Date, count: Int)]

    private var maxCount: Int {
        max(data.map(\.count).max() ?? 1, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("This Week")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack(alignment: .bottom, spacing: 6) {
                ForEach(data, id: \.date) { entry in
                    VStack(spacing: 2) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(entry.count > 0 ? Color.green : Color.secondary.opacity(0.2))
                            .frame(width: 28, height: max(4, CGFloat(entry.count) / CGFloat(maxCount) * 60))

                        Text(dayLabel(entry.date))
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return String(formatter.string(from: date).prefix(2))
    }
}
