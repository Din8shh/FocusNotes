import SwiftData
import SwiftUI

struct TaskDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Bindable var task: TaskItem
    var allTasks: [TaskItem]

    @State private var hasDueDate: Bool

    init(task: TaskItem, allTasks: [TaskItem]) {
        self.task = task
        self.allTasks = allTasks
        _hasDueDate = State(initialValue: task.dueDate != nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Title")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("Task title", text: $task.title)
                        .font(.title3.weight(.semibold))
                        .onChange(of: task.title) { _, _ in task.touch() }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Status")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Picker("Status", selection: $task.status) {
                        ForEach(TaskStatus.allCases) { status in
                            Text(status.label).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: task.status) { _, newValue in
                        if newValue == .done {
                            task.isFocused = false
                        }
                        task.touch()
                        try? modelContext.save()
                    }
                }

                Toggle("Add to Focus", isOn: $task.isFocused)
                    .onChange(of: task.isFocused) { _, _ in
                        task.touch()
                        try? modelContext.save()
                    }

                Toggle("Due date", isOn: $hasDueDate)
                    .onChange(of: hasDueDate) { _, enabled in
                        if enabled {
                            task.dueDate = task.dueDate ?? .now
                        } else {
                            task.dueDate = nil
                        }
                        task.touch()
                        try? modelContext.save()
                    }

                if hasDueDate {
                    DatePicker(
                        "Due",
                        selection: Binding(
                            get: { task.dueDate ?? .now },
                            set: { task.dueDate = $0; task.touch() }
                        ),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                }

                TimerCardView(task: task, allTasks: allTasks)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $task.notes)
                        .frame(minHeight: 140)
                        .padding(8)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .onChange(of: task.notes) { _, _ in task.touch() }
                }

                if !task.timerSessions.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Sessions")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        ForEach(task.timerSessions.sorted(by: { $0.startedAt > $1.startedAt }), id: \.id) { session in
                            HStack {
                                Text(session.mode.label)
                                Spacer()
                                Text(DateFormatting.formatDuration(seconds: session.durationSeconds))
                                    .monospacedDigit()
                            }
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Task")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .destructiveAction) {
                Button("Delete", role: .destructive) {
                    deleteTask()
                }
            }
        }
        .onDisappear {
            let trimmed = task.title.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                deleteTask()
            } else {
                task.title = trimmed
                try? modelContext.save()
            }
        }
    }

    private func deleteTask() {
        TimerEngine.shared.stopIfDeleting(task: task, context: modelContext)
        modelContext.delete(task)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NavigationStack {
        TaskDetailView(
            task: TaskItem(title: "Preview", notes: "Some notes", isFocused: true),
            allTasks: []
        )
    }
    .modelContainer(PreviewSampleData.container)
}
