import Foundation
import SwiftUI

enum PomodoroSettings {
    @AppStorage("pomodoroWorkMinutes") static var workMinutes: Int = 25
    @AppStorage("pomodoroBreakMinutes") static var breakMinutes: Int = 5

    static var workSeconds: Int { workMinutes * 60 }
    static var breakSeconds: Int { breakMinutes * 60 }

    static func phaseDuration(for phase: PomodoroPhase) -> Int {
        switch phase {
        case .work: workSeconds
        case .breakTime: breakSeconds
        }
    }
}
