import SwiftUI

struct QuickAddBar: View {
    @Binding var text: String
    var placeholder: String = "New task"
    var onSubmit: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "plus.circle.fill")
                .foregroundStyle(Color.accentColor)
                .font(.title3)

            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .submitLabel(.done)
                .onSubmit {
                    onSubmit()
                }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

#Preview {
    QuickAddBar(text: .constant(""), onSubmit: {})
        .padding()
}
