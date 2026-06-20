import SwiftData
import SwiftUI

struct TodayView: View {
    @Query(sort: \TaskItem.dueDate, order: .forward) private var allTasks: [TaskItem]

    private var todayTasks: [TaskItem] {
        let endOfToday = DateFormatting.endOfToday()
        return allTasks.filter { task in
            guard task.status != .done, let dueDate = task.dueDate else { return false }
            return dueDate <= endOfToday
        }
        .sorted { lhs, rhs in
            guard let left = lhs.dueDate, let right = rhs.dueDate else { return false }
            return left < right
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if todayTasks.isEmpty {
                    emptyState
                        .padding()
                } else {
                    VStack(spacing: 0) {
                        ForEach(todayTasks) { task in
                            NavigationLink {
                                TaskDetailView(task: task, allTasks: allTasks)
                            } label: {
                                TaskRowView(task: task)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)

                            if task.id != todayTasks.last?.id {
                                Divider()
                                    .padding(.leading, 16)
                            }
                        }
                    }
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Today")
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("Nothing due today")
                .font(.headline)
            Text("Tasks with due dates on or before today will appear here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

#Preview {
    TodayView()
        .modelContainer(PreviewSampleData.container)
}
