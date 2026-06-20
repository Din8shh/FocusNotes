import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TaskListView()
                .tabItem {
                    Label("Tasks", systemImage: "checklist")
                }

            FocusView()
                .tabItem {
                    Label("Focus", systemImage: "scope")
                }

            TodayView()
                .tabItem {
                    Label("Today", systemImage: "calendar")
                }
        }
        .tint(.accentColor)
    }
}

#Preview {
    ContentView()
        .modelContainer(PreviewSampleData.container)
}
