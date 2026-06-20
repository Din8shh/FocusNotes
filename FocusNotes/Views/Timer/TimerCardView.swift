import SwiftData
import SwiftUI

struct TimerCardView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var task: TaskItem
    var allTasks: [TaskItem]

    @State private var selectedMode: TimerMode = .elapsed
    private var engine = TimerEngine.shared

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { timeline in
            cardContent(now: timeline.date)
        }
        .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { _ in
            guard engine.isActive(task), task.activeTimerMode == .pomodoro else { return }
            engine.handlePomodoroTick(for: task, context: modelContext)
        }
        .onAppear {
            if let mode = task.activeTimerMode {
                selectedMode = mode
            }
        }
    }

    @ViewBuilder
    private func cardContent(now: Date) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(task.title)
                    .font(.headline)
                    .lineLimit(2)
                Spacer()
                if engine.isActive(task) {
                    Text("Running")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.accentColor.opacity(0.15))
                        .clipShape(Capsule())
                }
            }

            Picker("Mode", selection: $selectedMode) {
                ForEach(TimerMode.allCases) { mode in
                    Text(mode.label).tag(mode)
                }
            }
            .pickerStyle(.segmented)

            if selectedMode == .pomodoro && engine.isActive(task) && task.activeTimerMode == .pomodoro {
                HStack {
                    Spacer()
                    PomodoroRingView(
                        progress: engine.pomodoroProgress(for: task, now: now),
                        remainingSeconds: engine.pomodoroRemainingSeconds(for: task, now: now),
                        phaseLabel: task.pomodoroPhase?.label ?? "Focus"
                    )
                    Spacer()
                }
            } else {
                VStack(spacing: 6) {
                    Text(DateFormatting.formatDuration(seconds: engine.sessionElapsedSeconds(for: task, now: now)))
                        .font(.system(.largeTitle, design: .rounded).monospacedDigit())
                    Text("Total \(DateFormatting.formatDuration(seconds: engine.totalDisplaySeconds(for: task, now: now)))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
            }

            Button {
                engine.toggle(task: task, mode: selectedMode, context: modelContext, allTasks: allTasks)
            } label: {
                Text(engine.isActive(task) ? "Pause" : "Start")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(20)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

#Preview {
    TimerCardView(task: TaskItem(title: "Preview task", isFocused: true), allTasks: [])
        .padding()
        .modelContainer(PreviewSampleData.container)
}
