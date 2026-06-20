import SwiftData
import SwiftUI

struct TaskListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TaskItem.updatedAt, order: .reverse) private var tasks: [TaskItem]

    @State private var newTaskTitle = ""
    @FocusState private var isQuickAddFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    QuickAddBar(text: $newTaskTitle) {
                        addTask()
                    }
                    .focused($isQuickAddFocused)
                    .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                    .listRowBackground(Color.clear)
                }

                if tasks.isEmpty {
                    Section {
                        emptyState
                            .listRowBackground(Color.clear)
                    }
                } else {
                    Section {
                        ForEach(tasks) { task in
                            NavigationLink {
                                TaskDetailView(task: task, allTasks: tasks)
                            } label: {
                                TaskRowView(task: task)
                            }
                            .contextMenu {
                                taskContextMenu(for: task)
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    toggleDone(task)
                                } label: {
                                    Label(task.status == .done ? "Undo" : "Done", systemImage: "checkmark")
                                }
                                .tint(.green)
                            }
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button {
                                    toggleFocus(task)
                                } label: {
                                    Label(task.isFocused ? "Unpin" : "Focus", systemImage: "scope")
                                }
                                .tint(.blue)

                                Button(role: .destructive) {
                                    delete(task)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("All Tasks")
            .onAppear {
                TimerEngine.shared.restoreFromPersistence(tasks: tasks)
                isQuickAddFocused = true
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "note.text")
                .font(.system(size: 36))
                .foregroundStyle(.secondary)
            Text("No tasks yet")
                .font(.headline)
            Text("Add your first task above.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    @ViewBuilder
    private func taskContextMenu(for task: TaskItem) -> some View {
        Button {
            toggleFocus(task)
        } label: {
            Label(task.isFocused ? "Remove from Focus" : "Add to Focus", systemImage: "scope")
        }

        Button {
            toggleDone(task)
        } label: {
            Label(task.status == .done ? "Mark To Do" : "Mark Done", systemImage: "checkmark")
        }
    }

    private func addTask() {
        let trimmed = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let task = TaskItem(title: trimmed)
        modelContext.insert(task)
        try? modelContext.save()

        newTaskTitle = ""
        isQuickAddFocused = true
    }

    private func toggleDone(_ task: TaskItem) {
        task.status = task.status == .done ? .todo : .done
        if task.status == .done {
            task.isFocused = false
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        task.touch()
        try? modelContext.save()
    }

    private func toggleFocus(_ task: TaskItem) {
        task.isFocused.toggle()
        task.touch()
        try? modelContext.save()
    }

    private func delete(_ task: TaskItem) {
        TimerEngine.shared.stopIfDeleting(task: task, context: modelContext)
        modelContext.delete(task)
        try? modelContext.save()
    }
}

#Preview {
    TaskListView()
        .modelContainer(PreviewSampleData.container)
}
