import SwiftUI

/// A small read-only label on a rounded background.
struct Pill: View {
    let text: String
    var background = Color.primaryLight
    var color = Color.primaryDark
    var border: Color?

    var body: some View {
        Text(text).font(.cairo(12, .semiBold)).foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 4)
            .background(background, in: Capsule())
            .overlay { if let border { Capsule().stroke(border, lineWidth: 1) } }
    }
}

/// A tappable chip that is either on or off.
struct SelectableChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label).font(.cairo(14, .bold)).foregroundStyle(isSelected ? Color.white : .primaryDark)
                .padding(.horizontal, 18)
                .frame(minHeight: 40)
                .background(isSelected ? Color.brandPrimary : .white, in: Capsule())
                .overlay(Capsule().stroke(isSelected ? Color.brandPrimary : .dividerLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
