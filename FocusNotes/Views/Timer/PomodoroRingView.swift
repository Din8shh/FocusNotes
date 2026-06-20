import SwiftUI

struct PomodoroRingView: View {
    let progress: Double
    let remainingSeconds: Int
    let phaseLabel: String

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.secondary.opacity(0.2), lineWidth: 10)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.accentColor, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.25), value: progress)

            VStack(spacing: 4) {
                Text(phaseLabel)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(DateFormatting.formatDuration(seconds: remainingSeconds))
                    .font(.system(.title2, design: .rounded).monospacedDigit())
            }
        }
        .frame(width: 140, height: 140)
    }
}

#Preview {
    PomodoroRingView(progress: 0.35, remainingSeconds: 920, phaseLabel: "Focus")
        .padding()
}
