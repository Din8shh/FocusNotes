import SwiftData
import SwiftUI

enum PreviewSampleData {
    @MainActor
    static var container: ModelContainer {
        let schema = Schema([TaskItem.self, TimerSession.self])
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try! ModelContainer(for: schema, configurations: [config])
        seed(into: container.mainContext)
        return container
    }

    @MainActor
    static func seed(into context: ModelContext) {
        let focused = TaskItem(
            title: "Design focus screen",
            status: .inProgress,
            notes: "Keep the timer card prominent and calm.",
            dueDate: .now,
            isFocused: true,
            totalElapsedSeconds: 900
        )

        let backlog = TaskItem(
            title: "Review notes export options",
            status: .todo,
            notes: "",
            dueDate: Calendar.current.date(byAdding: .day, value: 2, to: .now),
            isFocused: true
        )

        let done = TaskItem(
            title: "Set up SwiftData models",
            status: .done,
            notes: "Completed in phase 1.",
            isFocused: false,
            totalElapsedSeconds: 1800
        )

        context.insert(focused)
        context.insert(backlog)
        context.insert(done)
    }
}
