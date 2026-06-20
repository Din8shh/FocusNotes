import Foundation

enum TimerMode: String, Codable, CaseIterable, Identifiable {
    case elapsed
    case pomodoro

    var id: String { rawValue }

    var label: String {
        switch self {
        case .elapsed: "Elapsed"
        case .pomodoro: "Pomodoro"
        }
    }
}

enum PomodoroPhase: String, Codable {
    case work
    case breakTime

    var label: String {
        switch self {
        case .work: "Focus"
        case .breakTime: "Break"
        }
    }
}
