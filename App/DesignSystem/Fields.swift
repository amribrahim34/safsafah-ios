import SwiftUI

/// The outlined box every text input sits in.
private struct OutlinedBox: ViewModifier {
    var isError: Bool
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .font(.cairo(16))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(minHeight: 56)
            .overlay(RoundedRectangle(cornerRadius: cornerRadius)
                .stroke(isError ? Color.errorRed : .gray, lineWidth: 1))
    }
}

extension View {
    func outlined(isError: Bool = false, cornerRadius: CGFloat = 4) -> some View {
        modifier(OutlinedBox(isError: isError, cornerRadius: cornerRadius))
    }
}

/// A text field with an optional caption above it and error text below it.
struct LabeledField: View {
    let label: String
    @Binding var text: String
    var isError = false
    var errorText: String?
    var axis = Axis.horizontal

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(.cairo(12)).foregroundStyle(isError ? Color.errorRed : .textSecondary)
            TextField("", text: $text, axis: axis)
                .outlined(isError: isError)
                .accessibilityLabel(label)
            if let errorText {
                Text(errorText).font(.cairo(12)).foregroundStyle(Color.errorRed).padding(.horizontal, 16)
            }
        }
    }
}
