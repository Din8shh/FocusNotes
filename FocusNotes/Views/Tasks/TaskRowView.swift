import SwiftUI

struct StatusChip: View {
    let status: TaskStatus

    var body: some View {
        Text(status.label)
            .font(.caption.weight(.medium))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(Capsule())
    }

    private var backgroundColor: Color {
        switch status {
        case .todo: Color.secondary.opacity(0.15)
        case .inProgress: Color.accentColor.opacity(0.15)
        case .done: Color.green.opacity(0.15)
        }
    }

    private var foregroundColor: Color {
        switch status {
        case .todo: .secondary
        case .inProgress: Color.accentColor
        case .done: .green
        }
    }
}

struct TaskRowView: View {
    let task: TaskItem
    var showsFocusIndicator: Bool = true

    private var engine = TimerEngine.shared

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.body)
                    .foregroundStyle(task.status == .done ? .secondary : .primary)
                    .strikethrough(task.status == .done)

                HStack(spacing: 8) {
                    StatusChip(status: task.status)

                    if let dueDate = task.dueDate {
                        Text(DateFormatting.dueDateFormatter.string(from: dueDate))
                            .font(.caption)
                            .foregroundStyle(
                                DateFormatting.isOverdue(dueDate) && task.status != .done ? .red : .secondary
                            )
                    }

                    if task.totalElapsedSeconds > 0 || task.isTimerRunning {
                        Label(
                            DateFormatting.formatDuration(seconds: engine.totalDisplaySeconds(for: task)),
                            systemImage: "timer"
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 8)

            if showsFocusIndicator && task.isFocused {
                Image(systemName: "scope")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.accentColor)
            }

            if engine.isActive(task) {
                Image(systemName: "play.circle.fill")
                    .foregroundStyle(Color.accentColor)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        TaskRowView(task: TaskItem(title: "Sample task", status: .inProgress, dueDate: .now, isFocused: true))
    }
}
