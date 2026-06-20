import SwiftData
import SwiftUI

@main
struct FocusNotesApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .onAppear {
                    NotificationService.requestAuthorization()
                }
        }
        .modelContainer(for: [TaskItem.self, TimerSession.self])
    }
}

private struct AppRootView: View {
    @Query(sort: \TaskItem.updatedAt, order: .reverse) private var tasks: [TaskItem]

    var body: some View {
        ContentView()
            .onAppear {
                TimerEngine.shared.restoreFromPersistence(tasks: tasks)
            }
            .onChange(of: tasks.count) { _, _ in
                TimerEngine.shared.restoreFromPersistence(tasks: tasks)
            }
    }
}
