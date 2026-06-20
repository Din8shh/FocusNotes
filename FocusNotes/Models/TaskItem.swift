import Foundation
import SwiftData

@Model
final class TaskItem {
    var id: UUID
    var title: String
    var statusRaw: String
    var notes: String
    var dueDate: Date?
    var isFocused: Bool
    var totalElapsedSeconds: Int
    var activeTimerStartedAt: Date?
    var activeTimerModeRaw: String?
    var pomodoroPhaseRaw: String?
    var pomodoroPhaseStartedAt: Date?
    var createdAt: Date
    var updatedAt: Date

    @Relationship(deleteRule: .cascade, inverse: \TimerSession.task)
    var timerSessions: [TimerSession]

    init(
        id: UUID = UUID(),
        title: String,
        status: TaskStatus = .todo,
        notes: String = "",
        dueDate: Date? = nil,
        isFocused: Bool = false,
        totalElapsedSeconds: Int = 0,
        activeTimerStartedAt: Date? = nil,
        activeTimerMode: TimerMode? = nil,
        pomodoroPhase: PomodoroPhase? = nil,
        pomodoroPhaseStartedAt: Date? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.statusRaw = status.rawValue
        self.notes = notes
        self.dueDate = dueDate
        self.isFocused = isFocused
        self.totalElapsedSeconds = totalElapsedSeconds
        self.activeTimerStartedAt = activeTimerStartedAt
        self.activeTimerModeRaw = activeTimerMode?.rawValue
        self.pomodoroPhaseRaw = pomodoroPhase?.rawValue
        self.pomodoroPhaseStartedAt = pomodoroPhaseStartedAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.timerSessions = []
    }

    var status: TaskStatus {
        get { TaskStatus(rawValue: statusRaw) ?? .todo }
        set { statusRaw = newValue.rawValue }
    }

    var activeTimerMode: TimerMode? {
        get {
            guard let raw = activeTimerModeRaw else { return nil }
            return TimerMode(rawValue: raw)
        }
        set { activeTimerModeRaw = newValue?.rawValue }
    }

    var pomodoroPhase: PomodoroPhase? {
        get {
            guard let raw = pomodoroPhaseRaw else { return nil }
            return PomodoroPhase(rawValue: raw)
        }
        set { pomodoroPhaseRaw = newValue?.rawValue }
    }

    var isTimerRunning: Bool {
        activeTimerStartedAt != nil
    }

    func touch() {
        updatedAt = .now
    }
}
