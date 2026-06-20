import Foundation
import Observation
import SwiftData
import UIKit

@Observable
@MainActor
final class TimerEngine {
    static let shared = TimerEngine()

    private(set) var activeTaskID: UUID?
    private(set) var isRunning: Bool = false

    private init() {}

    func restoreFromPersistence(tasks: [TaskItem]) {
        if let running = tasks.first(where: { $0.activeTimerStartedAt != nil }) {
            activeTaskID = running.id
            isRunning = true
        }
    }

    func activeTask(in tasks: [TaskItem]) -> TaskItem? {
        guard let activeTaskID else { return nil }
        return tasks.first { $0.id == activeTaskID }
    }

    func isActive(_ task: TaskItem) -> Bool {
        activeTaskID == task.id && isRunning
    }

    func start(task: TaskItem, mode: TimerMode, context: ModelContext, allTasks: [TaskItem]) {
        if let current = activeTask(in: allTasks), current.id != task.id {
            pause(task: current, context: context)
        } else if activeTaskID == task.id, isRunning {
            return
        } else if activeTaskID == task.id, !isRunning {
            resume(task: task, context: context)
            return
        }

        let now = Date.now
        task.activeTimerStartedAt = now
        task.activeTimerMode = mode
        task.pomodoroPhase = mode == .pomodoro ? .work : nil
        task.pomodoroPhaseStartedAt = mode == .pomodoro ? now : nil
        task.touch()

        activeTaskID = task.id
        isRunning = true

        if mode == .pomodoro {
            schedulePomodoroNotification(for: task)
        }

        try? context.save()
        haptic(.medium)
    }

    func pause(task: TaskItem? = nil, context: ModelContext, allTasks: [TaskItem]) {
        guard let target = task ?? activeTask(in: allTasks) else { return }
        pause(task: target, context: context)
    }

    private func pause(task: TaskItem, context: ModelContext) {
        guard let startedAt = task.activeTimerStartedAt else { return }

        let now = Date.now
        let elapsed = max(0, Int(now.timeIntervalSince(startedAt)))
        task.totalElapsedSeconds += elapsed
        recordSession(for: task, startedAt: startedAt, endedAt: now, duration: elapsed)

        task.activeTimerStartedAt = nil
        task.activeTimerMode = nil
        task.pomodoroPhase = nil
        task.pomodoroPhaseStartedAt = nil
        task.touch()

        if activeTaskID == task.id {
            activeTaskID = nil
            isRunning = false
        }

        NotificationService.cancelPendingPomodoroNotifications()
        try? context.save()
        haptic(.light)
    }

    private func resume(task: TaskItem, context: ModelContext) {
        let now = Date.now
        task.activeTimerStartedAt = now
        if task.activeTimerMode == .pomodoro {
            task.pomodoroPhaseStartedAt = now
            schedulePomodoroNotification(for: task)
        }
        task.touch()
        isRunning = true
        try? context.save()
        haptic(.medium)
    }

    func switchTask(to task: TaskItem, mode: TimerMode, context: ModelContext, allTasks: [TaskItem]) {
        if let current = activeTask(in: allTasks), current.id != task.id {
            pause(task: current, context: context)
        }
        start(task: task, mode: mode, context: context, allTasks: allTasks)
    }

    func toggle(task: TaskItem, mode: TimerMode, context: ModelContext, allTasks: [TaskItem]) {
        if isActive(task) {
            pause(task: task, context: context)
        } else {
            start(task: task, mode: mode, context: context, allTasks: allTasks)
        }
    }

    func stopIfDeleting(task: TaskItem, context: ModelContext) {
        if task.activeTimerStartedAt != nil {
            pause(task: task, context: context)
        }
        if activeTaskID == task.id {
            activeTaskID = nil
            isRunning = false
        }
    }

    func sessionElapsedSeconds(for task: TaskItem, now: Date = .now) -> Int {
        guard let startedAt = task.activeTimerStartedAt else { return 0 }
        return max(0, Int(now.timeIntervalSince(startedAt)))
    }

    func totalDisplaySeconds(for task: TaskItem, now: Date = .now) -> Int {
        task.totalElapsedSeconds + sessionElapsedSeconds(for: task, now: now)
    }

    func pomodoroRemainingSeconds(for task: TaskItem, now: Date = .now) -> Int {
        guard task.activeTimerMode == .pomodoro,
              let phase = task.pomodoroPhase,
              let phaseStartedAt = task.pomodoroPhaseStartedAt else {
            return PomodoroSettings.workSeconds
        }

        let duration = PomodoroSettings.phaseDuration(for: phase)
        let elapsed = max(0, Int(now.timeIntervalSince(phaseStartedAt)))
        return max(0, duration - elapsed)
    }

    func pomodoroProgress(for task: TaskItem, now: Date = .now) -> Double {
        guard task.activeTimerMode == .pomodoro,
              let phase = task.pomodoroPhase,
              let phaseStartedAt = task.pomodoroPhaseStartedAt else {
            return 0
        }

        let duration = Double(PomodoroSettings.phaseDuration(for: phase))
        guard duration > 0 else { return 0 }
        let elapsed = now.timeIntervalSince(phaseStartedAt)
        return min(1, max(0, elapsed / duration))
    }

    func handlePomodoroTick(for task: TaskItem, context: ModelContext) {
        guard isActive(task), task.activeTimerMode == .pomodoro else { return }
        guard pomodoroRemainingSeconds(for: task) <= 0 else { return }

        let now = Date.now
        guard let phase = task.pomodoroPhase,
              let phaseStartedAt = task.pomodoroPhaseStartedAt else { return }

        let phaseDuration = PomodoroSettings.phaseDuration(for: phase)
        let actualElapsed = max(0, Int(now.timeIntervalSince(phaseStartedAt)))

        if phase == .work {
            task.totalElapsedSeconds += actualElapsed
            recordSession(for: task, startedAt: phaseStartedAt, endedAt: now, duration: actualElapsed, mode: .pomodoro)
            task.pomodoroPhase = .breakTime
            task.pomodoroPhaseStartedAt = now
            NotificationService.schedulePomodoroEnd(
                in: TimeInterval(PomodoroSettings.breakSeconds),
                title: "Break time",
                body: "Take a short break before your next focus block."
            )
        } else {
            recordSession(for: task, startedAt: phaseStartedAt, endedAt: now, duration: actualElapsed, mode: .pomodoro)
            task.pomodoroPhase = .work
            task.pomodoroPhaseStartedAt = now
            NotificationService.schedulePomodoroEnd(
                in: TimeInterval(PomodoroSettings.workSeconds),
                title: "Focus block",
                body: "Time to get back to \(task.title)."
            )
        }

        task.activeTimerStartedAt = now
        task.touch()
        try? context.save()
        haptic(.success)
    }

    func handleBackgroundPause(context: ModelContext, allTasks: [TaskItem]) {
        guard let task = activeTask(in: allTasks), isRunning else { return }
        pause(task: task, context: context)
    }

    private func recordSession(
        for task: TaskItem,
        startedAt: Date,
        endedAt: Date,
        duration: Int,
        mode: TimerMode? = nil
    ) {
        guard duration > 0 else { return }
        let session = TimerSession(
            mode: mode ?? task.activeTimerMode ?? .elapsed,
            durationSeconds: duration,
            startedAt: startedAt,
            endedAt: endedAt,
            task: task
        )
        task.timerSessions.append(session)
    }

    private func schedulePomodoroNotification(for task: TaskItem) {
        NotificationService.cancelPendingPomodoroNotifications()
        let remaining = pomodoroRemainingSeconds(for: task)
        guard remaining > 0 else { return }

        let phase = task.pomodoroPhase ?? .work
        NotificationService.schedulePomodoroEnd(
            in: TimeInterval(remaining),
            title: phase == .work ? "Focus block complete" : "Break complete",
            body: phase == .work ? "Time for a break." : "Ready for another focus block?"
        )
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    private func haptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
}
