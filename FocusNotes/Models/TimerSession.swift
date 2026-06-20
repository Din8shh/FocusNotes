import Foundation
import SwiftData

@Model
final class TimerSession {
    var id: UUID
    var modeRaw: String
    var durationSeconds: Int
    var startedAt: Date
    var endedAt: Date?
    var task: TaskItem?

    init(
        id: UUID = UUID(),
        mode: TimerMode,
        durationSeconds: Int,
        startedAt: Date,
        endedAt: Date? = nil,
        task: TaskItem? = nil
    ) {
        self.id = id
        self.modeRaw = mode.rawValue
        self.durationSeconds = durationSeconds
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.task = task
    }

    var mode: TimerMode {
        get { TimerMode(rawValue: modeRaw) ?? .elapsed }
        set { modeRaw = newValue.rawValue }
    }
}
