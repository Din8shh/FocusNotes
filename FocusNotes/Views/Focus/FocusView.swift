import SwiftData
import SwiftUI

struct FocusView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<TaskItem> { $0.isFocused == true },
           sort: \TaskItem.updatedAt,
           order: .reverse)
    private var focusTasks: [TaskItem]

    @Query(sort: \TaskItem.updatedAt, order: .reverse) private var allTasks: [TaskItem]

    private var engine = TimerEngine.shared

    private var sortedFocusTasks: [TaskItem] {
        focusTasks.sorted { lhs, rhs in
            let lhsActive = engine.isActive(lhs)
            let rhsActive = engine.isActive(rhs)
            if lhsActive != rhsActive { return lhsActive }

            let lhsProgress = lhs.status == .inProgress
            let rhsProgress = rhs.status == .inProgress
            if lhsProgress != rhsProgress { return lhsProgress }

            return lhs.updatedAt > rhs.updatedAt
        }
    }

    private var activeTask: TaskItem? {
        sortedFocusTasks.first(where: { engine.isActive($0) }) ?? sortedFocusTasks.first
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    if let activeTask {
                        TimerCardView(task: activeTask, allTasks: allTasks)
                    }

                    if sortedFocusTasks.isEmpty {
                        emptyState
                    } else {
                        focusList
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Focus")
        }
    }

    private var focusList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pinned Tasks")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 4)

            VStack(spacing: 0) {
                ForEach(sortedFocusTasks) { task in
                    HStack(spacing: 12) {
                        NavigationLink {
                            TaskDetailView(task: task, allTasks: allTasks)
                        } label: {
                            TaskRowView(task: task)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.plain)

                        Button {
                            engine.switchTask(to: task, mode: task.activeTimerMode ?? .elapsed, context: modelContext, allTasks: allTasks)
                        } label: {
                            Image(systemName: engine.isActive(task) ? "pause.circle.fill" : "play.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Color.accentColor)
                        }
                        .buttonStyle(.plain)
                        .padding(.trailing, 12)
                    }

                    if task.id != sortedFocusTasks.last?.id {
                        Divider()
                            .padding(.leading, 16)
                    }
                }
            }
            .background(Color(.secondarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "scope")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("Nothing in Focus")
                .font(.headline)
            Text("Pin tasks from All Tasks to work on them here.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }
}

#Preview {
    FocusView()
        .modelContainer(PreviewSampleData.container)
}
